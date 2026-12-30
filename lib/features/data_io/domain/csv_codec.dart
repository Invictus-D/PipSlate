/// Zero-dependency RFC 4180 CSV parser & encoder with UTF-8 BOM support,
/// delimiter auto-detection, and Excel-compatible output.
class CsvCodecSimple {
  const CsvCodecSimple._();

  /// Detects `,`, `;`, or `\t` from the first non-empty line.
  static String detectDelimiter(String input) {
    final cleaned = input.startsWith('\uFEFF') ? input.substring(1) : input;
    final firstLine = cleaned
        .split(RegExp(r'\r\n|\r|\n'))
        .firstWhere((l) => l.trim().isNotEmpty, orElse: () => '');
    if (firstLine.isEmpty) return ',';

    int countOutsideQuotes(String delim) {
      var inQuotes = false;
      var count = 0;
      for (var i = 0; i < firstLine.length; i++) {
        final ch = firstLine[i];
        if (ch == '"') {
          if (inQuotes && i + 1 < firstLine.length && firstLine[i + 1] == '"') {
            i++;
          } else {
            inQuotes = !inQuotes;
          }
        } else if (!inQuotes && ch == delim) {
          count++;
        }
      }
      return count;
    }

    final comma = countOutsideQuotes(',');
    final semi = countOutsideQuotes(';');
    final tab = countOutsideQuotes('\t');
    if (tab > comma && tab > semi) return '\t';
    if (semi > comma) return ';';
    return ',';
  }

  /// Parses CSV text into rows of string cells. Handles quoted fields,
  /// escaped quotes (`""`), CRLF/LF newlines, and leading UTF-8 BOM.
  static List<List<String>> parse(String input, {String? delimiter}) {
    if (input.isEmpty) return const [];
    final text = input.startsWith('\uFEFF') ? input.substring(1) : input;
    final sep = delimiter ?? detectDelimiter(text);

    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    var inQuotes = false;
    var i = 0;

    void finishRow() {
      row.add(field.toString());
      field.clear();
      final isBlank = row.length == 1 && row.first.trim().isEmpty;
      if (!isBlank && rows.length >= 50001) {
        throw const FormatException('Import up to 50,000 rows at a time.');
      }
      if (!isBlank) rows.add(row);
      row = <String>[];
    }

    while (i < text.length) {
      final ch = text[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < text.length && text[i + 1] == '"') {
            field.write('"');
            i += 2;
            continue;
          }
          inQuotes = false;
          i++;
          continue;
        }
        field.write(ch);
        i++;
        continue;
      }

      if (ch == '"') {
        inQuotes = true;
        i++;
        continue;
      }
      if (ch == sep) {
        row.add(field.toString());
        field.clear();
        i++;
        continue;
      }
      if (ch == '\r') {
        if (i + 1 < text.length && text[i + 1] == '\n') i++;
        finishRow();
        i++;
        continue;
      }
      if (ch == '\n') {
        finishRow();
        i++;
        continue;
      }
      field.write(ch);
      i++;
    }

    if (field.isNotEmpty || row.isNotEmpty) {
      finishRow();
    }
    return rows;
  }

  /// Encodes rows into Excel-compatible CSV (`\r\n`, optional UTF-8 BOM).
  static String encode(
    List<List<Object?>> rows, {
    String delimiter = ',',
    bool includeBom = true,
  }) {
    final out = StringBuffer();
    if (includeBom) out.write('\uFEFF');

    for (var r = 0; r < rows.length; r++) {
      final row = rows[r];
      for (var c = 0; c < row.length; c++) {
        if (c > 0) out.write(delimiter);
        final raw = row[c]?.toString() ?? '';
        final needsQuote =
            raw.contains(delimiter) ||
            raw.contains('"') ||
            raw.contains('\n') ||
            raw.contains('\r');
        if (needsQuote) {
          out.write('"');
          out.write(raw.replaceAll('"', '""'));
          out.write('"');
        } else {
          out.write(raw);
        }
      }
      out.write('\r\n');
    }
    return out.toString();
  }
}
