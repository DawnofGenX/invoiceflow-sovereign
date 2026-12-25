import 'dart:convert';
import 'dart:math' as math;

/// Minimum alphanumeric characters for a PDF page's text layer to be treated
/// as real content instead of a stamp/watermark, avoiding a full-page OCR pass.
const int minMeaningfulTextChars = 32;

/// Watermark-safe native PDF page thresholds (Ticket 05).
const int minMeaningfulPdfAlnumChars = 60;
const int minMeaningfulPdfTokens = 12;
const int minMeaningfulPdfLines = 4;

/// Conservative client-side byte ceiling for `ocrLayoutJson` so uploads stay
/// well under Serverpod's `maxRequestSize: 524288` (512 KiB) RPC limit.
const int maxOcrLayoutJsonBytes = 380 * 1024;

final RegExp _alphanumeric = RegExp(r'[A-Za-z0-9]');
final RegExp _tightLeadingPunct = RegExp(r'^[:.,;)]');
final RegExp _whitespace = RegExp(r'\s+');

/// A single positioned token in unified top-left integer `0..1000` permille
/// coordinates (`conf` in `0..100`, `100` for native PDF.js text).
class OcrLayoutToken {
  final String text;
  final int x;
  final int y;
  final int w;
  final int h;
  final int conf;

  const OcrLayoutToken({
    required this.text,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.conf,
  });

  List<Object> toTuple() => [text, x, y, w, h, conf];
}

class OcrLayoutPage {
  final int pageNumber;
  final int width;
  final int height;
  final String source; // 'pdf' | 'ocr'
  final String unit; // 'word' | 'line'
  final List<OcrLayoutToken> tokens;

  const OcrLayoutPage({
    required this.pageNumber,
    required this.width,
    required this.height,
    required this.source,
    required this.unit,
    required this.tokens,
  });

  Map<String, Object?> toJson() => {
    'p': pageNumber,
    'w': width,
    'h': height,
    'src': source,
    'unit': unit,
    'toks': tokens.map((t) => t.toTuple()).toList(),
  };
}

class OcrExtractionResult {
  final String text;
  final String engine;
  final String? layoutJson;
  final bool layoutOmittedForSize;
  final String? diagnostics;

  const OcrExtractionResult({
    required this.text,
    required this.engine,
    this.layoutJson,
    this.layoutOmittedForSize = false,
    this.diagnostics,
  });
}

/// A single text item positioned in PDF page coordinates (origin bottom-left).
class PdfTextSpan {
  final String text;
  final double x;
  final double y;
  final double width;
  final double height;
  final bool hasEol;

  const PdfTextSpan({
    required this.text,
    required this.x,
    required this.y,
    this.width = 0,
    this.height = 10,
    this.hasEol = false,
  });
}

class _PdfLineBucket {
  double y;
  double maxHeight;
  final List<PdfTextSpan> spans;

  _PdfLineBucket(PdfTextSpan first)
    : y = first.y,
      maxHeight = math.max(1.0, first.height.abs()),
      spans = [first];
}

/// Reconstructs visual reading lines from positioned PDF text spans.
///
/// Sorts top-to-bottom (descending `y`) and left-to-right (ascending `x`).
/// Emits `'   '` (three spaces) across wide horizontal gaps so downstream
/// column-aware invoice parsing can preserve side-by-side headers and tables.
String reconstructPdfLines(List<PdfTextSpan> spans) {
  final nonEmpty = spans.where((s) => s.text.trim().isNotEmpty).toList();
  if (nonEmpty.isEmpty) return '';

  final sorted = [...nonEmpty]
    ..sort((a, b) {
      final yCmp = b.y.compareTo(a.y);
      if (yCmp != 0) return yCmp;
      return a.x.compareTo(b.x);
    });

  final rows = <_PdfLineBucket>[];
  for (final span in sorted) {
    final h = math.max(1.0, span.height.abs());
    _PdfLineBucket? target;
    for (final row in rows) {
      final tol = math.max(2.5, math.max(row.maxHeight, h) * 0.45);
      if ((span.y - row.y).abs() <= tol) {
        target = row;
        break;
      }
    }
    if (target == null) {
      rows.add(_PdfLineBucket(span));
    } else {
      target.spans.add(span);
      if (h > target.maxHeight) target.maxHeight = h;
    }
  }

  final outLines = <String>[];
  for (final row in rows) {
    row.spans.sort((a, b) => a.x.compareTo(b.x));
    final buf = StringBuffer();
    PdfTextSpan? prev;
    for (final span in row.spans) {
      final text = span.text.trim();
      if (text.isEmpty) continue;
      if (prev != null) {
        final prevText = prev.text.trim();
        final prevRight = prev.width > 0 ? prev.x + prev.width : prev.x;
        final gap = prevRight > 0 ? span.x - prevRight : 0.0;
        final colThreshold = math.max(12.0, row.maxHeight * 1.15);
        if (prev.width > 0 && gap > colThreshold) {
          buf.write('   ');
        } else if (!prevText.endsWith('-') &&
            !_tightLeadingPunct.hasMatch(text)) {
          buf.write(' ');
        }
      }
      buf.write(text);
      prev = span;
    }
    final line = buf.toString().trim();
    if (line.isNotEmpty) outLines.add(line);
  }
  return outLines.join('\n');
}

/// Whether [text] contains enough letters/digits to count as extracted content.
bool hasMeaningfulText(String text) =>
    _alphanumeric.allMatches(text).take(minMeaningfulTextChars).length >=
    minMeaningfulTextChars;

/// Watermark-safe gate deciding whether a PDF page carries native digital text
/// (`>= 60` alnum chars, `>= 12` tokens, AND `>= 4` non-empty visual lines).
bool hasMeaningfulPdfPage(List<PdfTextSpan> spans, String reconstructedText) {
  if (spans.isEmpty || reconstructedText.trim().isEmpty) return false;
  final alnumCount = _alphanumeric
      .allMatches(reconstructedText)
      .take(minMeaningfulPdfAlnumChars)
      .length;
  if (alnumCount < minMeaningfulPdfAlnumChars) return false;
  final lines = reconstructedText
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();
  if (lines.length < minMeaningfulPdfLines) return false;
  var tokenCount = 0;
  for (final line in lines) {
    tokenCount += line.split(_whitespace).where((t) => t.isNotEmpty).length;
    if (tokenCount >= minMeaningfulPdfTokens) return true;
  }
  return false;
}

/// Converts PDF.js bottom-left spans into unified top-left `0..1000` permille
/// word tokens (`conf = 100`). Multi-word spans split proportionally on
/// whitespace so digital PDFs and scanned Tesseract TSV share one granularity.
List<OcrLayoutToken> pdfSpansToLayoutTokens(
  List<PdfTextSpan> spans,
  double pageWidth,
  double pageHeight,
) {
  if (pageWidth <= 0 || pageHeight <= 0 || spans.isEmpty) return const [];
  final out = <OcrLayoutToken>[];
  for (final span in spans) {
    final trimmed = span.text.trim();
    if (trimmed.isEmpty) continue;
    final words = trimmed.split(_whitespace).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) continue;

    final hRaw = math.max(1.0, span.height.abs());
    final topY = (pageHeight - (span.y + hRaw)).clamp(0.0, pageHeight);
    final hPermille = (hRaw / pageHeight * 1000.0).round().clamp(1, 1000);
    final yPermille = (topY / pageHeight * 1000.0).round().clamp(0, 1000);

    final totalSpanWidth = span.width > 0
        ? span.width
        : trimmed.length * hRaw * 0.55;
    final totalChars = math.max(1, trimmed.length);
    var searchStart = 0;
    for (final word in words) {
      final idx = trimmed.indexOf(word, searchStart);
      final charStart = idx >= 0 ? idx : searchStart;
      searchStart = charStart + word.length;
      final wordX = span.x + totalSpanWidth * (charStart / totalChars);
      final wordW = totalSpanWidth * (word.length / totalChars);
      out.add(
        OcrLayoutToken(
          text: word,
          x: (wordX / pageWidth * 1000.0).round().clamp(0, 1000),
          y: yPermille,
          w: (wordW / pageWidth * 1000.0).round().clamp(1, 1000),
          h: hPermille,
          conf: 100,
        ),
      );
    }
  }
  return out;
}

/// Parses Tesseract TSV output (word level `5`) into unified `0..1000`
/// permille tokens, subtracting any preprocessing border padding [pad].
List<OcrLayoutToken> parseTesseractTsvToTokens(
  String tsv, {
  required int contentWidth,
  required int contentHeight,
  int pad = 0,
}) {
  if (contentWidth <= 0 || contentHeight <= 0 || tsv.isEmpty) return const [];
  final out = <OcrLayoutToken>[];
  final lines = tsv.split(RegExp(r'\r?\n'));
  for (var i = 1; i < lines.length; i++) {
    final line = lines[i];
    if (line.isEmpty) continue;
    final cols = line.split('\t');
    if (cols.length < 12 || cols[0] != '5') continue;
    final text = cols.sublist(11).join('\t').trim();
    if (text.isEmpty) continue;
    final left = (double.tryParse(cols[6]) ?? 0.0) - pad;
    final top = (double.tryParse(cols[7]) ?? 0.0) - pad;
    final width = double.tryParse(cols[8]) ?? 0.0;
    final height = double.tryParse(cols[9]) ?? 0.0;
    final conf = (double.tryParse(cols[10]) ?? 0.0).round().clamp(0, 100);
    out.add(
      OcrLayoutToken(
        text: text,
        x: (left / contentWidth * 1000.0).round().clamp(0, 1000),
        y: (top / contentHeight * 1000.0).round().clamp(0, 1000),
        w: (width / contentWidth * 1000.0).round().clamp(1, 1000),
        h: (height / contentHeight * 1000.0).round().clamp(1, 1000),
        conf: conf,
      ),
    );
  }
  return out;
}

/// Encodes compact UTF-8 page-grouped layout JSON, omitting the payload if it
/// exceeds [maxBytes] so uploads never trigger HTTP 413.
({String? layoutJson, bool omittedForSize}) encodeOcrLayoutJson({
  required String engine,
  required List<OcrLayoutPage> pages,
  int maxBytes = maxOcrLayoutJsonBytes,
}) {
  if (pages.isEmpty) return (layoutJson: null, omittedForSize: false);
  final encoded = jsonEncode({
    'v': 1,
    'engine': engine,
    'pages': pages.map((p) => p.toJson()).toList(),
  });
  if (utf8.encode(encoded).length > maxBytes) {
    return (layoutJson: null, omittedForSize: true);
  }
  return (layoutJson: encoded, omittedForSize: false);
}

/// Joins per-page OCR/text-layer output into a single trimmed document string.
String joinOcrPages(Iterable<String> pages) {
  final parts = <String>[];
  for (final page in pages) {
    final trimmed = page.trim();
    if (trimmed.isNotEmpty) parts.add(trimmed);
  }
  return parts.join('\n\n');
}
