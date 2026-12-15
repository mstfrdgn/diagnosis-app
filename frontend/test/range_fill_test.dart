import 'package:diagnostic_app/services/range_fill.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('computeRangesFromRows', () {
    test('fills every variable when all columns match', () {
      final result = computeRangesFromRows([
        ['age', 'temp', 'sex'],
        ['30', '37.5', 'M'],
        ['12', '39', 'F'],
        ['65', '36.2', 'F'],
      ], ['age', 'temp']);

      expect(result.noColumn, isEmpty);
      expect(result.noValues, isEmpty);
      expect(result.noMatchingColumns, isFalse);
      expect(result.ranges['age']!.min, 12);
      expect(result.ranges['age']!.max, 65);
      expect(result.ranges['temp']!.min, 36.2);
      expect(result.ranges['temp']!.max, 39);
    });

    test('lists variables without a column on a partial match', () {
      final result = computeRangesFromRows([
        ['age', 'extra'],
        ['30', '1'],
      ], ['age', 'temp', 'Age2']);

      expect(result.ranges.keys, ['age']);
      expect(result.noColumn, ['temp', 'Age2']);
      expect(result.noValues, isEmpty);
      expect(result.noMatchingColumns, isFalse);
    });

    test('matches names exactly (case-sensitive, trimmed header)', () {
      final result = computeRangesFromRows([
        [' age ', 'Temp'],
        ['30', '37'],
      ], ['age', 'temp']);

      expect(result.ranges.keys, ['age']);
      expect(result.noColumn, ['temp']);
    });

    test('reports no match when no column matches', () {
      final result = computeRangesFromRows([
        ['a', 'b'],
        ['1', '2'],
      ], ['age', 'temp']);

      expect(result.ranges, isEmpty);
      expect(result.noColumn, ['age', 'temp']);
      expect(result.noMatchingColumns, isTrue);
    });

    test('handles an empty file as no match', () {
      final result = computeRangesFromRows(const [], ['age']);
      expect(result.noMatchingColumns, isTrue);
    });

    test('ignores empty, non-numeric, non-finite cells and short rows', () {
      final result = computeRangesFromRows([
        ['age', 'note', 'temp'],
        ['', 'x', 'abc'],
        ['40', 'y', 'NaN'],
        ['n/a', 'z', 'Infinity'],
        ['20'],
        [null, null, '  '],
      ], ['age', 'temp']);

      expect(result.ranges['age']!.min, 20);
      expect(result.ranges['age']!.max, 40);
      expect(result.noValues, ['temp']);
      expect(result.noColumn, isEmpty);
      expect(result.noMatchingColumns, isFalse);
    });

    test('rounds the minimum down and the maximum up to 2 decimals', () {
      final result = computeRangesFromRows([
        ['x', 'y', 'z'],
        ['0.125', '-1.234', '0.29'],
        ['3.141', '-0.001', '0.57'],
      ], ['x', 'y', 'z']);

      expect(result.ranges['x']!.min, 0.12);
      expect(result.ranges['x']!.max, 3.15);
      expect(result.ranges['y']!.min, -1.24);
      expect(result.ranges['y']!.max, -0.0);
      // Already two decimals: unchanged despite floating-point error.
      expect(result.ranges['z']!.min, 0.29);
      expect(result.ranges['z']!.max, 0.57);
    });
  });
}
