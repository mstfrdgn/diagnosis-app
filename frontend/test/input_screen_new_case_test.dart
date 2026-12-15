import 'package:diagnostic_app/config/app_config.dart';
import 'package:diagnostic_app/config/app_config_notifier.dart';
import 'package:diagnostic_app/models/model_configuration.dart';
import 'package:diagnostic_app/models/model_domain.dart';
import 'package:diagnostic_app/models/orange_variable.dart';
import 'package:diagnostic_app/models/prediction_result.dart';
import 'package:diagnostic_app/screens/input_screen.dart';
import 'package:diagnostic_app/screens/result_screen.dart';
import 'package:diagnostic_app/services/api_service.dart';
import 'package:diagnostic_app/services/model_config_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// "New case" must give an empty form, and "Edit this case" must keep the
/// values — not only in the fields but also in what the next prediction
/// sends (before 1.3.0 the fields kept showing values that were no longer
/// submitted).
void main() {
  const domain = ModelDomain(
    features: [
      OrangeVariable(
        name: 'temperature',
        type: VariableType.continuous,
        role: VariableRole.feature,
      ),
    ],
    classVar: OrangeVariable(
      name: 'diagnosis',
      type: VariableType.discrete,
      role: VariableRole.classVar,
      values: ['Negative', 'Positive'],
    ),
  );

  const args = InputScreenArgs(
    domain: domain,
    modelPath: 'model.pkcls',
    modelConfig: ModelConfiguration(
      groups: ['Vitals'],
      variableGroups: {'temperature': 'Vitals'},
      variableRanges: {},
    ),
  );

  GoRouter buildRouter() => GoRouter(
        initialLocation: '/input',
        routes: [
          GoRoute(
            path: '/input',
            builder: (_, __) => const InputScreen(initialArgs: args),
          ),
          // Stand-in result screen: only the way back matters here.
          GoRoute(
            path: '/result',
            builder: (context, __) => Scaffold(
              body: Column(
                children: [
                  TextButton(
                    onPressed: () => context.pop(ResultExit.newCase),
                    child: const Text('STUB NEW'),
                  ),
                  TextButton(
                    onPressed: () => context.pop(ResultExit.editCase),
                    child: const Text('STUB EDIT'),
                  ),
                ],
              ),
            ),
          ),
        ],
      );

  Future<_RecordingApiService> pumpInput(WidgetTester tester) async {
    final api = _RecordingApiService();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AppConfigNotifier(const AppConfig()),
          ),
          ChangeNotifierProvider(create: (_) => ModelConfigNotifier({})),
          Provider<ApiService>.value(value: api),
        ],
        child: MaterialApp.router(routerConfig: buildRouter()),
      ),
    );
    await tester.pumpAndSettle();
    return api;
  }

  Future<void> predictAndReturn(WidgetTester tester, String stubButton) async {
    await tester.tap(find.text('Predict'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(stubButton));
    await tester.pumpAndSettle();
  }

  String fieldText(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText)).controller.text;

  testWidgets('Edit this case keeps the values in the form and the request',
      (tester) async {
    final api = await pumpInput(tester);
    await tester.enterText(find.byType(TextFormField), '39.5');

    await predictAndReturn(tester, 'STUB EDIT');

    expect(fieldText(tester), '39.5');
    await tester.tap(find.text('Predict'));
    await tester.pumpAndSettle();
    expect(api.requests.last['temperature'], 39.5);
  });

  testWidgets('New case clears the form and the request', (tester) async {
    final api = await pumpInput(tester);
    await tester.enterText(find.byType(TextFormField), '39.5');

    await predictAndReturn(tester, 'STUB NEW');

    expect(fieldText(tester), isEmpty);
    await tester.tap(find.text('Predict'));
    await tester.pumpAndSettle();
    expect(api.requests.last['temperature'], isNull);
  });
}

class _RecordingApiService extends ApiService {
  _RecordingApiService() : super(baseUrl: 'http://localhost');

  final requests = <Map<String, dynamic>>[];

  @override
  Future<PredictionResult> predict(Map<String, dynamic> values) async {
    requests.add(Map.of(values));
    return PredictionResult(
      predictedClass: 'Positive',
      probabilities: const {'Negative': 0.1, 'Positive': 0.9},
      timestamp: DateTime(2026, 12, 15),
    );
  }
}
