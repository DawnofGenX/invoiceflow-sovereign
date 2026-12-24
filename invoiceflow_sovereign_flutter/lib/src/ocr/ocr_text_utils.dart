/// Minimum alphanumeric characters for a PDF page's text layer to be treated
/// as real content instead of a stamp/watermark, avoiding a full-page OCR pass.
const int minMeaningfulTextChars = 32;

final RegExp _alphanumeric = RegExp(r'[A-Za-z0-9]');

/// Whether [text] contains enough letters/digits to count as extracted content.
bool hasMeaningfulText(String text) =>
    _alphanumeric.allMatches(text).take(minMeaningfulTextChars).length >=
    minMeaningfulTextChars;

/// Joins per-page OCR/text-layer output into a single trimmed document string.
String joinOcrPages(Iterable<String> pages) {
  final parts = <String>[];
  for (final page in pages) {
    final trimmed = page.trim();
    if (trimmed.isNotEmpty) parts.add(trimmed);
  }
  return parts.join('\n\n');
}
