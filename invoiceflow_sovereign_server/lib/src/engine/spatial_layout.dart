/// Pure-Dart 2D spatial row/column clustering and buyer-region detection over
/// unified top-left `0..1000` permille [LayoutDocument] tokens.
library;

import 'dart:math' as math;

import 'layout_types.dart';

class SpatialCell {
  final int page;
  final int x;
  final int y;
  final int w;
  final int h;
  final int conf;
  final String text;
  final String source; // 'pdf' | 'ocr'
  final List<LayoutToken> tokens;

  const SpatialCell({
    required this.page,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.conf,
    required this.text,
    required this.source,
    required this.tokens,
  });

  int get right => x + w;
  int get bottom => y + h;
  double get centerX => x + w / 2.0;
  double get centerY => y + h / 2.0;

  List<int> toProvenance() => [page, x, y, w, h, conf];
}

class SpatialRow {
  final int page;
  final int y;
  final int bottom;
  final List<SpatialCell> cells;

  const SpatialRow({
    required this.page,
    required this.y,
    required this.bottom,
    required this.cells,
  });

  String get joinedText => cells.map((c) => c.text).join('   ');
}

class SpatialRegion {
  final int page;
  final int xMin;
  final int xMax;
  final int yMin;
  final int yMax;

  const SpatialRegion({
    required this.page,
    required this.xMin,
    required this.xMax,
    required this.yMin,
    required this.yMax,
  });

  bool containsCell(SpatialCell cell) =>
      cell.page == page &&
      cell.centerX >= xMin &&
      cell.centerX <= xMax &&
      cell.y >= yMin &&
      cell.y <= yMax;
}

class SpatialLayout {
  final Map<int, List<SpatialRow>> pages;
  final List<SpatialRow> allRows;
  final List<SpatialCell> allCells;
  final List<SpatialRegion> buyerRegions;
  final List<String> reconstructedLines;

  const SpatialLayout({
    required this.pages,
    required this.allRows,
    required this.allCells,
    required this.buyerRegions,
    required this.reconstructedLines,
  });

  static final _symbolsOnly = RegExp(r'^[^A-Za-z0-9]+$');
  static final _shortNoDigits = RegExp(r'^[^0-9]{1,3}$');
  static const _allowedShortOcrWords = {
    'id',
    'no',
    'po',
    'to',
    'by',
    'in',
    'us',
    'uk',
    'eu',
    'va',
    'ny',
    'ca',
    'tx',
    'ar',
    'nv',
    'ok',
    'nj',
    'fl',
    'ks',
    'la',
    'ct',
    'oh',
    'co',
    'de',
    'md',
    'ne',
    'ak',
    'and',
    'tax',
    'vat',
    'gst',
    'due',
    'qty',
    'usd',
    'eur',
    'gbp',
    'inr',
    'zar',
    'nad',
    'cad',
    'aud',
  };

  static final _inlineMetaStart = RegExp(
    r'^(?:invoice|date:?|due|po|p\.o\.?|bill|buyer|ship|send|terms:?|address:?|email:?|tel:?|gstin|vat)\b',
    caseSensitive: false,
  );
  static final _buyerHeading = RegExp(
    r'^(?:bill[\s_-]*to|billed[\s_-]*to|ship[\s_-]*to|send[\s_-]*to|sold[\s_-]*to|customer|buyer|client|deliver[\s_-]*to|invoice[\s_-]*to)\b',
    caseSensitive: false,
  );
  static final _regionStop = RegExp(
    r'\b(?:description|items|quantity|qty|unit\s+price|thank\s+you|sub[\s_-]*total|grand\s+total|total\s*:|amount[\s_-]*due|balance[\s_-]*due|payment\s+details|bank\s+name)\b',
    caseSensitive: false,
  );

  static bool _keepToken(LayoutToken tok, String source) {
    if (source != 'ocr') return true;
    final t = tok.text.trim();
    if (t.isEmpty) return false;
    if (tok.h <= 4) return false;
    if (tok.conf < 40 && t.length == 1) return false;
    if (tok.conf >= 45) return true;
    if (_symbolsOnly.hasMatch(t)) return false;
    if (_shortNoDigits.hasMatch(t) &&
        !_allowedShortOcrWords.contains(t.toLowerCase())) {
      return false;
    }
    return true;
  }

  static SpatialLayout fromDocument(LayoutDocument doc) {
    final pagesMap = <int, List<SpatialRow>>{};
    final allRows = <SpatialRow>[];
    final allCells = <SpatialCell>[];
    final buyerRegions = <SpatialRegion>[];
    final lines = <String>[];

    for (final page in doc.pages) {
      final filtered = page.tokens
          .where((t) => _keepToken(t, page.source))
          .toList()
        ..sort((a, b) {
          final yc = a.y.compareTo(b.y);
          return yc != 0 ? yc : a.x.compareTo(b.x);
        });

      final buckets = <List<LayoutToken>>[];
      for (final tok in filtered) {
        List<LayoutToken>? best;
        var bestDist = double.infinity;
        for (final row in buckets) {
          final avgCy =
              row.fold<double>(0.0, (s, r) => s + r.centerY) / row.length;
          final maxH = row.fold<int>(1, (m, r) => math.max(m, r.h));
          final tol = math.max(9.0, math.min(maxH, tok.h) * 0.65);
          final dist = (tok.centerY - avgCy).abs();
          if (dist <= tol && dist < bestDist) {
            bestDist = dist;
            best = row;
          }
        }
        if (best == null) {
          buckets.add([tok]);
        } else {
          best.add(tok);
        }
      }

      buckets.sort((a, b) {
        final ay = a.fold<int>(1000, (m, t) => math.min(m, t.y));
        final by = b.fold<int>(1000, (m, t) => math.min(m, t.y));
        return ay.compareTo(by);
      });

      final pageRows = <SpatialRow>[];
      for (final bucket in buckets) {
        bucket.sort((a, b) => a.x.compareTo(b.x));
        final cells = <SpatialCell>[];
        var current = <LayoutToken>[bucket.first];
        for (var i = 1; i < bucket.length; i++) {
          final prev = current.last;
          final tok = bucket[i];
          final gap = tok.x - prev.right;
          final avgCharW = (prev.w / math.max(1, prev.text.length)).clamp(
            6.0,
            18.0,
          );
          final wideGap = gap > math.max(36.0, avgCharW * 2.8);
          final metaBreak = gap > 18 && _inlineMetaStart.hasMatch(tok.text);
          if (wideGap || metaBreak) {
            cells.add(_makeCell(page.pageNumber, page.source, current));
            current = [tok];
          } else {
            current.add(tok);
          }
        }
        cells.add(_makeCell(page.pageNumber, page.source, current));

        final rowY = cells.fold<int>(1000, (m, c) => math.min(m, c.y));
        final rowBottom = cells.fold<int>(0, (m, c) => math.max(m, c.bottom));
        final row = SpatialRow(
          page: page.pageNumber,
          y: rowY,
          bottom: rowBottom,
          cells: cells,
        );
        pageRows.add(row);
        allRows.add(row);
        allCells.addAll(cells);
        lines.add(row.joinedText);
      }

      // Compute column-scoped buyer regions bounded vertically by table/total rows.
      for (final cell in allCells.where((c) => c.page == page.pageNumber)) {
        if (!_buyerHeading.hasMatch(cell.text.trim())) continue;
        final xMin = (cell.x - 60).clamp(0, 1000);
        final xMax = math.max(cell.right + 220, cell.x + 360).clamp(0, 1000);
        final yMin = (cell.y - 5).clamp(0, 1000);
        var yMax = (cell.y + 230).clamp(0, 1000);
        for (final other in pageRows) {
          if (other.y <= cell.bottom + 8 || other.y >= yMax) continue;
          final stopsInCol = other.cells.any((oc) {
            final overlaps = oc.centerX >= xMin && oc.centerX <= xMax;
            final wideHeader = other.cells.length >= 3 && oc.y > cell.bottom + 20;
            return (overlaps || wideHeader) && _regionStop.hasMatch(oc.text);
          });
          if (stopsInCol) {
            yMax = other.y - 1;
            break;
          }
        }
        buyerRegions.add(
          SpatialRegion(
            page: page.pageNumber,
            xMin: xMin,
            xMax: xMax,
            yMin: yMin,
            yMax: yMax,
          ),
        );
      }

      pagesMap[page.pageNumber] = pageRows;
    }

    return SpatialLayout(
      pages: pagesMap,
      allRows: allRows,
      allCells: allCells,
      buyerRegions: buyerRegions,
      reconstructedLines: lines,
    );
  }

  static SpatialCell _makeCell(
    int page,
    String source,
    List<LayoutToken> tokens,
  ) {
    var x0 = 1000;
    var y0 = 1000;
    var x1 = 0;
    var y1 = 0;
    var confSum = 0;
    for (final t in tokens) {
      if (t.x < x0) x0 = t.x;
      if (t.y < y0) y0 = t.y;
      if (t.right > x1) x1 = t.right;
      if (t.bottom > y1) y1 = t.bottom;
      confSum += t.conf;
    }
    return SpatialCell(
      page: page,
      x: x0.clamp(0, 1000),
      y: y0.clamp(0, 1000),
      w: (x1 - x0).clamp(1, 1000),
      h: (y1 - y0).clamp(1, 1000),
      conf: (confSum / tokens.length).round().clamp(0, 100),
      text: tokens.map((t) => t.text).join(' ').trim(),
      source: source,
      tokens: tokens,
    );
  }

  bool isInBuyerRegion(SpatialCell cell) {
    for (final region in buyerRegions) {
      if (region.containsCell(cell)) return true;
    }
    return false;
  }

  static String _normCompact(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');

  /// Finds the best matching [SpatialCell] for provenance attachment.
  SpatialCell? findProvenanceCell(
    String value, {
    bool Function(SpatialCell cell)? prefer,
  }) {
    final needle = _normCompact(value);
    if (needle.isEmpty) return null;
    SpatialCell? fallback;
    for (final cell in allCells) {
      final hay = _normCompact(cell.text);
      if (hay.isEmpty) continue;
      if (hay == needle || hay.contains(needle)) {
        if (prefer == null || prefer(cell)) return cell;
        fallback ??= cell;
      }
    }
    if (fallback != null) return fallback;
    // Token-level fallback for single tokens split across rows/formatting.
    for (final cell in allCells) {
      for (final tok in cell.tokens) {
        final hay = _normCompact(tok.text);
        if (hay == needle || (needle.length >= 4 && hay.contains(needle))) {
          return SpatialCell(
            page: cell.page,
            x: tok.x,
            y: tok.y,
            w: tok.w,
            h: tok.h,
            conf: tok.conf,
            text: tok.text,
            source: cell.source,
            tokens: [tok],
          );
        }
      }
    }
    return null;
  }
}
