import 'dart:io';

import 'package:diagnostic_app/config/app_config.dart';
import 'package:diagnostic_app/models/model_domain.dart';
import 'package:diagnostic_app/models/orange_variable.dart';
import 'package:diagnostic_app/models/prediction_result.dart';
import 'package:diagnostic_app/services/api_service.dart';
import 'package:diagnostic_app/services/batch_prediction_service.dart';
import 'package:diagnostic_app/services/decimal_comma.dart';
import 'package:diagnostic_app/services/range_fill.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// CSV files from German and other European locales use `;` between fields
/// and `,` as the decimal mark. Numeric cells of such files must be read as
/// numbers; everything else must stay exactly as written.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('decimal_comma');
    // Batch results are written next to the session logs.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => tempDir.path,
    );
  });

  tearDown(() => tempDir.deleteSync(recursive: true));

  String writeFile(String name, String content) {
    final file = File(p.join(tempDir.path, name))..writeAsStringSync(content);
    return file.path;
  }

  group('normalizeDecimalComma', () {
    test('converts decimal-comma numbers from a ";" CSV', () {
      expect(normalizeDecimalComma('51,6', semicolonCsv: true), '51.6');
      expect(normalizeDecimalComma('-0,25', semicolonCsv: true), '-0.25');
      expect(normalizeDecimalComma(' 3,0 ', semicolonCsv: true), '3.0');
    });

    test('leaves everything else unchanged', () {
      expect(normalizeDecimalComma('51,6', semicolonCsv: false), '51,6');
      expect(normalizeDecimalComma('51.6', semicolonCsv: true), '51.6');
      expect(normalizeDecimalComma('1,234,5', semicolonCsv: true), '1,234,5');
      expect(normalizeDecimalComma('a,b', semicolonCsv: true), 'a,b');
      expect(normalizeDecimalComma(',5', semicolonCsv: true), ',5');
      expect(normalizeDecimalComma('', semicolonCsv: true), '');
    });
  });

  group('readTable', () {
    test('reports a ";" CSV', () async {
      final table = await BatchPredictionService.readTable(
        writeFile('semi.csv', 'hct_d0;wbc_d0\n51,6;4,2\n'),
      );
      expect(table.semicolonCsv, isTrue);
      expect(table.rows[1], ['51,6', '4,2']);
    });

    test('reports a "," CSV as not semicolon', () async {
      final table = await BatchPredictionService.readTable(
        writeFile('comma.csv', 'hct_d0,wbc_d0\n"51,6",4.2\n'),
      );
      expect(table.semicolonCsv, isFalse);
    });

    test('reports an .xlsx as not semicolon', () async {
      final table = await BatchPredictionService.readTable(
        p.join('test', 'fixtures', 'cases.xlsx'),
      );
      expect(table.semicolonCsv, isFalse);
    });
  });

  group('range fill', () {
    Future<RangeFillResult> fill(String path) async {
      final table = await BatchPredictionService.readTable(path);
      return computeRangesFromRows(
        table.rows,
        ['hct_d0'],
        semicolonCsv: table.semicolonCsv,
      );
    }

    test('reads decimal commas from a ";" CSV', () async {
      final result = await fill(
        writeFile('semi.csv', 'hct_d0;sex\n51,6;M\n38,25;F\n'),
      );
      expect(result.noValues, isEmpty);
      expect(result.ranges['hct_d0']!.min, 38.25);
      expect(result.ranges['hct_d0']!.max, 51.6);
    });

    test('does not reinterpret decimal commas in a "," CSV', () async {
      final result = await fill(writeFile('comma.csv', 'hct_d0,sex\n"51,6",M\n'));
      expect(result.ranges, isEmpty);
      expect(result.noValues, ['hct_d0']);
    });
  });

  group('batch prediction', () {
    const domain = ModelDomain(
      features: [
        OrangeVariable(
          name: 'hct_d0',
          type: VariableType.continuous,
          role: VariableRole.feature,
        ),
        OrangeVariable(
          name: 'group',
          type: VariableType.discrete,
          role: VariableRole.feature,
          values: ['a,b', 'c'],
        ),
      ],
      classVar: OrangeVariable(
        name: 'outcome',
        type: VariableType.discrete,
        role: VariableRole.classVar,
        values: ['no', 'yes'],
      ),
    );

    Future<List<Map<String, dynamic>>> run(String path) async {
      final api = _RecordingApiService();
      await BatchPredictionService(api).run(
        inputPath: path,
        domain: domain,
        modelPath: 'model.pkcls',
        config: const AppConfig(),
      );
      return api.requests;
    }

    test('sends 51.6 for a numeric value from a ";" CSV', () async {
      final requests = await run(
        writeFile('semi.csv', 'hct_d0;group\n51,6;a,b\n40;c\n'),
      );
      expect(requests[0], {'hct_d0': '51.6', 'group': 'a,b'});
      expect(requests[1], {'hct_d0': '40', 'group': 'c'});
    });

    test('sends values of a "," CSV unchanged', () async {
      final requests = await run(
        writeFile('comma.csv', 'hct_d0,group\n"51,6","a,b"\n51.6,c\n'),
      );
      expect(requests[0], {'hct_d0': '51,6', 'group': 'a,b'});
      expect(requests[1], {'hct_d0': '51.6', 'group': 'c'});
    });
  });
}

class _RecordingApiService extends ApiService {
  _RecordingApiService() : super(baseUrl: 'http://localhost');

  final requests = <Map<String, dynamic>>[];

  @override
  Future<PredictionResult> predict(Map<String, dynamic> values) async {
    requests.add(Map.of(values));
    return PredictionResult(
      predictedClass: 'yes',
      probabilities: const {'no': 0.2, 'yes': 0.8},
      timestamp: DateTime(2026, 12, 15),
    );
  }
}
