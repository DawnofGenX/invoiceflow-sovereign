/// Pure-Dart compact layout representation for browser-extracted positioned
/// text tokens (`[text, x, y, w, h, conf]` in unified top-left integer
/// `0..1000` permille coordinates).
///
/// Transient during extraction: never stored verbatim in Postgres.
library;

import 'dart:convert';

class LayoutToken {
  final String text;
  final int x;
  final int y;
  final int w;
  final int h;
  final int conf;

  const LayoutToken({
    required this.text,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.conf,
  });

  int get right => x + w;
  int get bottom => y + h;
  double get centerY => y + h / 2.0;
}

class LayoutPage {
  final int pageNumber;
  final int width;
  final int height;
  final String source; // 'pdf' | 'ocr'
  final String unit; // 'word' | 'line'
  final List<LayoutToken> tokens;

  const LayoutPage({
    required this.pageNumber,
    required this.width,
    required this.height,
    required this.source,
    required this.unit,
    required this.tokens,
  });
}

class FieldProvenance {
  final int page;
  final int x;
  final int y;
  final int w;
  final int h;
  final int conf;

  const FieldProvenance({
    required this.page,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.conf,
  });

  List<int> toCompactTuple() => [page, x, y, w, h, conf];
}

class LayoutDocument {
  final int version;
  final String engine;
  final List<LayoutPage> pages;

  const LayoutDocument({
    required this.version,
    required this.engine,
    required this.pages,
  });

  int get totalTokens =>
      pages.fold<int>(0, (sum, page) => sum + page.tokens.length);

  List<String> get pageSources => pages.map((p) => p.source).toList();

  Map<String, dynamic> summaryDiagnostics() => {
    'version': version,
    'engine': engine,
    'page_count': pages.length,
    'token_count': totalTokens,
    'page_sources': pageSources,
    'page_units': pages.map((p) => p.unit).toList(),
  };

  /// Safely decodes a compact UTF-8 `ocrLayoutJson` payload (schema `v == 1`).
  /// Returns `null` on empty, malformed, or unsupported input without throwing.
  static LayoutDocument? tryParse(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } catch (_) {
      return null;
    }
    if (decoded is! Map) return null;
    final v = decoded['v'];
    if (v != 1) return null;
    final engineRaw = decoded['engine'];
    final engine = (engineRaw is String && engineRaw.trim().isNotEmpty)
        ? engineRaw.trim()
        : 'unknown';
    final rawPages = decoded['pages'];
    if (rawPages is! List) return null;

    final pages = <LayoutPage>[];
    for (var i = 0; i < rawPages.length; i++) {
      final rawPage = rawPages[i];
      if (rawPage is! Map) return null;
      final pageNum = _asInt(rawPage['p']) ?? (i + 1);
      final width = _asInt(rawPage['w']) ?? 0;
      final height = _asInt(rawPage['h']) ?? 0;
      final sourceRaw = rawPage['src']?.toString().trim() ?? 'unknown';
      final source = (sourceRaw == 'pdf' || sourceRaw == 'ocr')
          ? sourceRaw
          : 'unknown';
      final unitRaw = rawPage['unit']?.toString().trim() ?? 'word';
      final unit = (unitRaw == 'word' || unitRaw == 'line') ? unitRaw : 'word';
      final rawToks = rawPage['toks'];
      if (rawToks is! List) return null;

      final tokens = <LayoutToken>[];
      for (final rawTok in rawToks) {
        if (rawTok is! List || rawTok.length < 6) continue;
        final text = rawTok[0]?.toString() ?? '';
        if (text.trim().isEmpty) continue;
        final x = _asInt(rawTok[1]);
        final y = _asInt(rawTok[2]);
        final w = _asInt(rawTok[3]);
        final h = _asInt(rawTok[4]);
        final conf = _asInt(rawTok[5]);
        if (x == null || y == null || w == null || h == null || conf == null) {
          continue;
        }
        tokens.add(
          LayoutToken(
            text: text,
            x: x.clamp(0, 1000),
            y: y.clamp(0, 1000),
            w: w.clamp(1, 1000),
            h: h.clamp(1, 1000),
            conf: conf.clamp(0, 100),
          ),
        );
      }
      pages.add(
        LayoutPage(
          pageNumber: pageNum,
          width: width,
          height: height,
          source: source,
          unit: unit,
          tokens: tokens,
        ),
      );
    }

    return LayoutDocument(version: 1, engine: engine, pages: pages);
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num && value.isFinite) return value.round();
    if (value is String) return num.tryParse(value)?.round();
    return null;
  }
}
