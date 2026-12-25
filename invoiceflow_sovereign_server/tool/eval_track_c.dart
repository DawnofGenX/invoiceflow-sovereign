import 'dart:convert';
import 'dart:io';

import 'package:invoiceflow_sovereign_server/src/engine/engine_types.dart';
import 'package:invoiceflow_sovereign_server/src/engine/parser.dart';

/// Strict Track C (`source=internal-synthetic`) scorer for `poNumber` and
/// `bankAccount` present exactness (≥95.0%) and absent specificity (≥99.0%).
final _legalSuffixes = RegExp(
  r'\b(?:inc|incorporated|llc|ltd|limited|corp|corporation|co|company|gmbh|plc|sarl|s\.a\.|sa|bv|pty|lp|llp)\.?$',
  caseSensitive: false,
);

String normVendor(String s) {
  var v = s
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  while (true) {
    final next = v.replaceFirst(_legalSuffixes, '').trim();
    if (next == v) break;
    v = next;
  }
  return v;
}

String normAccount(String s) =>
    s.toUpperCase().replaceAll(RegExp(r'[\s\-_]+'), '').trim();

String? normIsoDate(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  const months = {
    'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
    'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
  };
  final m = RegExp(r'^(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})$').firstMatch(raw.trim());
  if (m != null) {
    final mon = months[m.group(2)!.toLowerCase()];
    final d = int.parse(m.group(1)!);
    final y = int.parse(m.group(3)!);
    return '${y.toString().padLeft(4, '0')}-${mon!.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
  }
  return raw.toLowerCase();
}

String? formatIso(DateTime? dt) => dt == null
    ? null
    : '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

Map<String, int> _newCounts() => {
  'poPresentHit': 0, 'poPresentTotal': 0,
  'poAbsentOk': 0, 'poAbsentTotal': 0,
  'bkPresentHit': 0, 'bkPresentTotal': 0,
  'bkAbsentOk': 0, 'bkAbsentTotal': 0,
  'core4Hit': 0, 'count': 0,
};

void _print(String label, Map<String, int> c) {
  String pct(int h, int t) => t == 0 ? 'N/A' : '${(100.0 * h / t).toStringAsFixed(1)}%';
  String gate(int h, int t, double thr) => (t > 0 && h / t >= thr) ? 'PASS' : 'FAIL';
  stdout.writeln('\n=== $label (n=${c['count']}, allCore4=${c['core4Hit']}/${c['count']} ${pct(c['core4Hit']!, c['count']!)}) ===');
  stdout.writeln('  poNumber present:     ${c['poPresentHit']}/${c['poPresentTotal']} (${pct(c['poPresentHit']!, c['poPresentTotal']!)}) [${gate(c['poPresentHit']!, c['poPresentTotal']!, 0.95)}]');
  stdout.writeln('  poNumber absent:      ${c['poAbsentOk']}/${c['poAbsentTotal']} (${pct(c['poAbsentOk']!, c['poAbsentTotal']!)}) [${gate(c['poAbsentOk']!, c['poAbsentTotal']!, 0.99)}]');
  stdout.writeln('  bankAccount present:  ${c['bkPresentHit']}/${c['bkPresentTotal']} (${pct(c['bkPresentHit']!, c['bkPresentTotal']!)}) [${gate(c['bkPresentHit']!, c['bkPresentTotal']!, 0.95)}]');
  stdout.writeln('  bankAccount absent:   ${c['bkAbsentOk']}/${c['bkAbsentTotal']} (${pct(c['bkAbsentOk']!, c['bkAbsentTotal']!)}) [${gate(c['bkAbsentOk']!, c['bkAbsentTotal']!, 0.99)}]');
}

void main(List<String> args) {
  final ocr = jsonDecode(File(args[0]).readAsStringSync()) as Map<String, dynamic>;
  final slice = jsonDecode(File(args[1]).readAsStringSync()) as Map<String, dynamic>;
  final gtById = <String, Map<String, dynamic>>{
    for (final raw in (slice['track_c'] as List))
      (raw as Map)['id'].toString(): Map<String, dynamic>.from(raw),
  };

  final overall = _newCounts();
  final byFmt = {'pdf': _newCounts(), 'scan': _newCounts()};
  final misses = <String>[];

  for (final raw in (ocr['results'] as List)) {
    final r = Map<String, dynamic>.from(raw as Map);
    final id = r['id'].toString();
    final meta = gtById[id]!;
    final gt = Map<String, dynamic>.from(meta['groundTruth'] as Map);
    final fmt = r['format'].toString();
    final parsed = InvoiceParser.parse(
      EngineInput(
        fileName: r['sliceFile'].toString(),
        rawText: r['extractedText']?.toString() ?? '',
        layout: LayoutDocument.tryParse(r['layoutJson']?.toString()),
      ),
    );

    final core4Ok =
        normAlnum(gt['invoiceNumber'].toString()) == normAlnum(parsed.invoiceNumber ?? '') &&
        parsed.vendorName != null &&
        normVendor(gt['vendorName'].toString()) == normVendor(parsed.vendorName!) &&
        parsed.amountCents == (gt['amountCents'] as num).toInt() &&
        normIsoDate(gt['invoiceDate'].toString()) == formatIso(parsed.invoiceDate);

    for (final b in [overall, byFmt[fmt]!]) {
      b['count'] = b['count']! + 1;
      if (core4Ok) b['core4Hit'] = b['core4Hit']! + 1;
    }

    final expPo = gt['poNumber']?.toString();
    if (expPo != null && expPo.isNotEmpty) {
      final hit = normAlnum(expPo) == normAlnum(parsed.poNumber ?? '');
      for (final b in [overall, byFmt[fmt]!]) {
        b['poPresentTotal'] = b['poPresentTotal']! + 1;
        if (hit) b['poPresentHit'] = b['poPresentHit']! + 1;
      }
      if (!hit && misses.length < 15) misses.add('$id poPresent exp="$expPo" act="${parsed.poNumber}"');
    } else {
      final ok = parsed.poNumber == null || parsed.poNumber!.trim().isEmpty;
      for (final b in [overall, byFmt[fmt]!]) {
        b['poAbsentTotal'] = b['poAbsentTotal']! + 1;
        if (ok) b['poAbsentOk'] = b['poAbsentOk']! + 1;
      }
      if (!ok && misses.length < 15) misses.add('$id poAbsent HALLUCINATED act="${parsed.poNumber}"');
    }

    final expBk = gt['bankAccount']?.toString();
    if (expBk != null && expBk.isNotEmpty) {
      final hit = parsed.bankAccount != null && normAccount(expBk) == normAccount(parsed.bankAccount!);
      for (final b in [overall, byFmt[fmt]!]) {
        b['bkPresentTotal'] = b['bkPresentTotal']! + 1;
        if (hit) b['bkPresentHit'] = b['bkPresentHit']! + 1;
      }
      if (!hit && misses.length < 15) misses.add('$id bkPresent exp="$expBk" act="${parsed.bankAccount}"');
    } else {
      final ok = parsed.bankAccount == null || parsed.bankAccount!.trim().isEmpty;
      for (final b in [overall, byFmt[fmt]!]) {
        b['bkAbsentTotal'] = b['bkAbsentTotal']! + 1;
        if (ok) b['bkAbsentOk'] = b['bkAbsentOk']! + 1;
      }
      if (!ok && misses.length < 15) misses.add('$id bkAbsent HALLUCINATED act="${parsed.bankAccount}"');
    }
  }

  File(args[2]).writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'source': 'internal-synthetic',
      'externalRequests': (ocr['externalRequests'] as List?)?.length ?? 0,
      'pageErrors': (ocr['pageErrors'] as List?)?.length ?? 0,
      'tesseractActive': ocr['tesseractActive'] ?? 0,
      'overall': overall,
      'byFormat': byFmt,
      'misses': misses,
    }),
  );

  _print('TRACK C OVERALL (source=internal-synthetic)', overall);
  _print('pdf', byFmt['pdf']!);
  _print('scan', byFmt['scan']!);
  if (misses.isNotEmpty) {
    stdout.writeln('\nMisses (${misses.length}):');
    for (final m in misses) {
      stdout.writeln('  - $m');
    }
  }
}
