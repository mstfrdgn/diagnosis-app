/// Spreadsheets in German and other European locales save CSV files with
/// `;` between fields and `,` as the decimal mark (`51,6`). Neither Dart's
/// `double.tryParse` nor the backend's `float()` reads that, so a numeric
/// cell from such a file would count as missing.
final _decimalCommaNumber = RegExp(r'^-?\d+,\d+$');

/// Returns [cell] with its decimal comma turned into a dot (`51,6` → `51.6`)
/// when it comes from a CSV read with `;` as the delimiter
/// ([semicolonCsv]) and looks like a decimal-comma number. Anything else —
/// including every cell of a `,` CSV or an `.xlsx` workbook — is returned
/// unchanged.
///
/// Apply it only to values of numeric (continuous) variables: categorical
/// values must reach the model exactly as written in the file.
String normalizeDecimalComma(String cell, {required bool semicolonCsv}) {
  if (!semicolonCsv) return cell;
  final trimmed = cell.trim();
  if (!_decimalCommaNumber.hasMatch(trimmed)) return cell;
  return trimmed.replaceFirst(',', '.');
}
