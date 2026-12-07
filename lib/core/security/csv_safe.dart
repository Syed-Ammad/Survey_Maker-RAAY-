/// Formula-injection-safe CSV builder (brief Section 8.5).
abstract final class CsvSafe {
  static const Set<String> _dangerousPrefixes = {'=', '+', '-', '@', '\t', '\r'};

  /// Neutralizes Excel/Sheets formula injection and escapes quotes/newlines.
  static String sanitizeCell(String raw) {
    var value = raw;
    if (value.isNotEmpty && _dangerousPrefixes.contains(value[0])) {
      value = "'$value";
    }
    final needsQuotes =
        value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (needsQuotes) {
      final escaped = value.replaceAll('"', '""');
      return '"$escaped"';
    }
    return value;
  }

  /// Builds an RFC-4180 compliant CSV string with formula-injection protection.
  static String buildCsv({
    required List<String> headers,
    required List<List<String>> rows,
  }) {
    final buffer = StringBuffer();
    buffer.writeln(headers.map(sanitizeCell).join(','));
    for (final row in rows) {
      buffer.writeln(row.map(sanitizeCell).join(','));
    }
    return buffer.toString();
  }
}
