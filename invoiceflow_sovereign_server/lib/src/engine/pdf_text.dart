import 'dart:convert';
import 'dart:io' show ZLibCodec;
import 'dart:typed_data';

/// Result of deterministic, dependency-free PDF text-layer extraction.
class PdfTextResult {
  final String text;
  final bool isPdf;
  final bool encrypted;
  final int streamsScanned;
  final String? error;

  const PdfTextResult({
    required this.text,
    required this.isPdf,
    required this.encrypted,
    required this.streamsScanned,
    this.error,
  });

  bool get hasText => text.trim().isNotEmpty;
}

/// Minimal digital text-layer PDF extractor.
///
/// Supports uncompressed and FlateDecode content streams with literal (`Tj`,
/// `'`, `"`) and array (`TJ`) text operators, including UTF-16BE hex strings.
/// Image-only/scanned or encrypted PDFs return no text and fail closed upstream
/// (no OCR or external AI is attempted).
PdfTextResult extractPdfText(Uint8List bytes) {
  if (bytes.isEmpty) {
    return const PdfTextResult(
      text: '',
      isPdf: false,
      encrypted: false,
      streamsScanned: 0,
      error: 'empty file',
    );
  }
  final raw = latin1.decode(bytes, allowInvalid: true);
  if (!raw.contains('%PDF-')) {
    return const PdfTextResult(
      text: '',
      isPdf: false,
      encrypted: false,
      streamsScanned: 0,
      error: 'missing %PDF- header',
    );
  }
  // Encrypted PDFs cannot be read without the password; fail closed.
  final encrypted = raw.contains('/Encrypt');
  if (encrypted) {
    return const PdfTextResult(
      text: '',
      isPdf: true,
      encrypted: true,
      streamsScanned: 0,
      error: 'encrypted PDF',
    );
  }

  final streamRe = RegExp(r'stream\r?\n');
  final chunks = <String>[];
  var scanned = 0;
  var searchFrom = 0;
  while (true) {
    final m = streamRe.firstMatch(raw.substring(searchFrom));
    if (m == null) break;
    final streamStart = searchFrom + m.end;
    final endIdx = raw.indexOf('endstream', streamStart);
    if (endIdx < 0) break;
    scanned++;
    final dictStart = streamStart - 2000 < 0 ? 0 : streamStart - 2000;
    final dict = raw.substring(dictStart, streamStart);
    final isFlate = dict.contains('/FlateDecode') || dict.contains('/Fl ');
    var body = raw.substring(streamStart, endIdx);
    // Trim a single trailing newline before endstream (stream length excludes it
    // in most generators, and zlib tolerates trailing whitespace poorly).
    if (body.endsWith('\r\n')) {
      body = body.substring(0, body.length - 2);
    } else if (body.endsWith('\n')) {
      body = body.substring(0, body.length - 1);
    }
    List<int> decodedBytes = latin1.encode(body);
    if (isFlate) {
      try {
        decodedBytes = ZLibCodec().decode(decodedBytes);
      } catch (_) {
        try {
          decodedBytes = ZLibCodec(raw: true).decode(decodedBytes);
        } catch (_) {
          // Not a readable Flate stream (e.g. image/font); skip it.
          searchFrom = endIdx + 9;
          continue;
        }
      }
    }
    final content = latin1.decode(decodedBytes, allowInvalid: true);
    final text = _extractTextOps(content);
    if (text.trim().isNotEmpty) chunks.add(text);
    searchFrom = endIdx + 9;
  }

  final cleaned = _normalize(chunks.join('\n'));
  return PdfTextResult(
    text: cleaned,
    isPdf: true,
    encrypted: false,
    streamsScanned: scanned,
    error: cleaned.isEmpty ? 'no text layer found (scanned/image-only PDF)' : null,
  );
}

String _normalize(String input) {
  final lines = <String>[];
  for (final line in input.split(RegExp(r'\r?\n'))) {
    final t = line.replaceAll(RegExp(r'[\u0000-\u0008\u000B\u000C\u000E-\u001F]'), ' ').trim();
    if (t.isNotEmpty) lines.add(t.replaceAll(RegExp(r'\s+'), ' '));
  }
  return lines.join('\n');
}

String _extractTextOps(String s) {
  final out = StringBuffer();
  final pending = <String>[];
  var i = 0;

  void flush() {
    if (pending.isEmpty) return;
    final joined = pending.join();
    pending.clear();
    if (joined.trim().isEmpty) return;
    out.writeln(joined);
  }

  while (i < s.length) {
    final c = s[i];
    if (c == '(') {
      final r = _readLiteralString(s, i);
      if (r != null) {
        pending.add(r.value);
        i = r.next;
        continue;
      }
      i++;
      continue;
    }
    if (c == '<' && i + 1 < s.length && s[i + 1] != '<') {
      final r = _readHexString(s, i);
      if (r != null) {
        pending.add(r.value);
        i = r.next;
        continue;
      }
      i++;
      continue;
    }
    if (c == '<' && i + 1 < s.length && s[i + 1] == '<') {
      i += 2;
      continue;
    }
    if (c == '>' && i + 1 < s.length && s[i + 1] == '>') {
      i += 2;
      continue;
    }
    if (c == "'" || c == '"') {
      flush();
      i++;
      continue;
    }
    if (_isLetter(c)) {
      var j = i + 1;
      while (j < s.length && (_isLetter(s[j]) || _isDigit(s[j]) || s[j] == '*')) {
        j++;
      }
      final op = s.substring(i, j);
      if (op == 'Tj' || op == 'TJ') {
        flush();
      }
      i = j;
      continue;
    }
    i++;
  }
  flush();
  return out.toString();
}

bool _isLetter(String c) {
  final u = c.codeUnitAt(0);
  return (u >= 65 && u <= 90) || (u >= 97 && u <= 122);
}

bool _isDigit(String c) {
  final u = c.codeUnitAt(0);
  return u >= 48 && u <= 57;
}

class _ReadString {
  final String value;
  final int next;
  const _ReadString(this.value, this.next);
}

_ReadString? _readLiteralString(String s, int start) {
  if (start >= s.length || s[start] != '(') return null;
  final bytes = <int>[];
  var depth = 1;
  var i = start + 1;
  while (i < s.length) {
    final c = s[i];
    if (c == '\\') {
      i++;
      if (i >= s.length) break;
      final e = s[i];
      switch (e) {
        case 'n':
          bytes.add(0x0A);
          i++;
          break;
        case 'r':
          bytes.add(0x0D);
          i++;
          break;
        case 't':
          bytes.add(0x09);
          i++;
          break;
        case 'b':
          bytes.add(0x08);
          i++;
          break;
        case 'f':
          bytes.add(0x0C);
          i++;
          break;
        case '(':
        case ')':
        case '\\':
          bytes.add(e.codeUnitAt(0));
          i++;
          break;
        case '\r':
        case '\n':
          // Line continuation.
          if (e == '\r' && i + 1 < s.length && s[i + 1] == '\n') i += 2;
          else i++;
          break;
        default:
          if (_isDigit(e)) {
            var oct = '';
            var k = 0;
            while (k < 3 && i < s.length && _isDigit(s[i])) {
              oct += s[i];
              i++;
              k++;
            }
            bytes.add(int.parse(oct, radix: 8) & 0xFF);
          } else {
            bytes.add(e.codeUnitAt(0));
            i++;
          }
      }
      continue;
    }
    if (c == '(') {
      depth++;
      bytes.add(0x28);
      i++;
      continue;
    }
    if (c == ')') {
      depth--;
      i++;
      if (depth == 0) {
        return _ReadString(_decodePdfBytes(bytes), i);
      }
      bytes.add(0x29);
      continue;
    }
    bytes.add(c.codeUnitAt(0) & 0xFF);
    i++;
  }
  return null;
}

_ReadString? _readHexString(String s, int start) {
  if (start >= s.length || s[start] != '<') return null;
  final hex = StringBuffer();
  var i = start + 1;
  while (i < s.length && s[i] != '>') {
    final c = s[i];
    if (!_isWhitespace(c)) hex.write(c);
    i++;
  }
  if (i >= s.length) return null;
  var h = hex.toString();
  if (h.length.isOdd) h += '0';
  final bytes = <int>[];
  for (var k = 0; k + 1 < h.length; k += 2) {
    final v = int.tryParse(h.substring(k, k + 2), radix: 16);
    if (v == null) return null;
    bytes.add(v);
  }
  return _ReadString(_decodePdfBytes(bytes), i + 1);
}

bool _isWhitespace(String c) =>
    c == ' ' || c == '\n' || c == '\r' || c == '\t' || c == '\f' || c == '\u0000';

String _decodePdfBytes(List<int> bytes) {
  if (bytes.length >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF) {
    final units = <int>[];
    for (var i = 2; i + 1 < bytes.length; i += 2) {
      units.add((bytes[i] << 8) | bytes[i + 1]);
    }
    return String.fromCharCodes(units);
  }
  try {
    return utf8.decode(bytes, allowMalformed: false);
  } catch (_) {
    return latin1.decode(bytes, allowInvalid: true);
  }
}
