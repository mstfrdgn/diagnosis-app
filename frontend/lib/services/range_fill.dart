import 'decimal_comma.dart';

/// A min/max pair computed from a data file for one numeric variable.
class FilledRange {
  const FilledRange(this.min, this.max);

  final double min;
  final double max;
}

/// Outcome of [computeRangesFromRows].
class RangeFillResult {
  const RangeFillResult({
    required this.ranges,
    required this.noColumn,
    required this.noValues,
  });

  /// Variable name → range, for every variable that had a matching column
  /// with at least one numeric value.
  final Map<String, FilledRange> ranges;

  /// Variables with no column of exactly the same name.
  final List<String> noColumn;

  /// Variables whose column exists but holds no numeric value at all.
  final List<String> noValues;

  /// True when not a single requested variable had a matching column.
  bool get noMatchingColumns => ranges.isEmpty && noValues.isEmpty;
}

/// Computes the min/max of each of [numericVariables] from [rows] — header
/// first, as returned by `BatchPredictionService.readTable`.
///
/// Columns are matched by exact (trimmed) name, like batch prediction does.
/// Empty, non-numeric and non-finite cells are ignored. For a CSV read with
/// `;` as the delimiter ([semicolonCsv]) decimal commas are accepted. The
/// minimum is rounded down and the maximum rounded up to two decimals, so
/// every value in the file still lies within the range.
RangeFillResult computeRangesFromRows(
  List<List<dynamic>> rows,
  List<String> numericVariables, {
  bool semicolonCsv = false,
}) {
  final header = rows.isEmpty
      ? const <String>[]
      : rows.first.map((cell) => cell?.toString().trim() ?? '').toList();
  final ranges = <String, FilledRange>{};
  final noColumn = <String>[];
  final noValues = <String>[];

  for (final name in numericVariables) {
    final index = header.indexOf(name);
    if (index < 0) {
      noColumn.add(name);
      continue;
    }
    double? min;
    double? max;
    for (final row in rows.skip(1)) {
      if (index >= row.length) continue;
      final value = double.tryParse(normalizeDecimalComma(
        row[index]?.toString().trim() ?? '',
        semicolonCsv: semicolonCsv,
      ));
      if (value == null || !value.isFinite) continue;
      if (min == null || value < min) min = value;
      if (max == null || value > max) max = value;
    }
    if (min == null || max == null) {
      noValues.add(name);
    } else {
      ranges[name] = FilledRange(floorTo2(min), ceilTo2(max));
    }
  }

  return RangeFillResult(ranges: ranges, noColumn: noColumn, noValues: noValues);
}

/// Rounds [value] down to two decimals. The small tolerance keeps values
/// such as 0.29 (stored as 28.999… after scaling) from dropping a cent.
double floorTo2(double value) => (value * 100 + 1e-9).floorToDouble() / 100;

/// Rounds [value] up to two decimals; see [floorTo2] for the tolerance.
double ceilTo2(double value) => (value * 100 - 1e-9).ceilToDouble() / 100;
