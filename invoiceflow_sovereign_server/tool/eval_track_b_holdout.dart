import 'dart:convert';
import 'dart:io';

import 'package:invoiceflow_sovereign_server/src/engine/engine_types.dart';
import 'package:invoiceflow_sovereign_server/src/engine/parser.dart';

/// Strict frozen Track B (`FATURA2` 300-scan unseen-template holdout) scorer.
/// Implements exact Ticket 04 normalizers, white vs colored splits,
/// per-template breakdowns, and present/absent specificity for `poNumber` and
/// `bankAccount`.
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

String _normSpaces(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

String? normIsoDate(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final s = raw.trim();
  final iso = DateTime.tryParse(s);
  if (iso != null) {
    return '${iso.year.toString().padLeft(4, '0')}-${iso.month.toString().padLeft(2, '0')}-${iso.day.toString().padLeft(2, '0')}';
  }
  const months = {
    'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
    'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
  };
  final dmyWord = RegExp(
    r'^(\d{1,2})[\s\-\/\.]+([A-Za-z]{3,9}),?[\s\-\/\.]+(\d{4})$',
  ).firstMatch(s);
  if (dmyWord != null) {
    final mon = months[dmyWord.group(2)!.substring(0, 3).toLowerCase()];
    final d = int.tryParse(dmyWord.group(1)!);
    final y = int.tryParse(dmyWord.group(3)!);
    if (mon != null && d != null && y != null) {
      return '${y.toString().padLeft(4, '0')}-${mon.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
    }
  }
  return s.toLowerCase();
}

String? formatIso(DateTime? dt) => dt == null
    ? null
    : '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

bool _amountInOcr(String text, int amountCents) {
  final fixed = (amountCents / 100.0).toStringAsFixed(2);
  if (text.contains(fixed) || text.contains(fixed.replaceAll('.', ','))) {
    return true;
  }
  final parts = fixed.split('.');
  final whole = parts[0];
  final dec = parts[1];
  if (whole.length > 3) {
    final buf = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buf.write(',');
      buf.write(whole[i]);
    }
    if (text.contains('$buf.$dec')) return true;
    if (text.contains('${buf.toString().replaceAll(',', ' ')}.$dec')) return true;
  }
  return false;
}

bool _dateInOcr(String text, String iso) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso);
  if (m == null) return false;
  final y = m.group(1)!;
  final mm = m.group(2)!;
  final dd = m.group(3)!;
  final dInt = int.parse(dd).toString();
  const monAbbr = [
    '', 'jan', 'feb', 'mar', 'apr', 'may', 'jun',
    'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
  ];
  final abbr = monAbbr[int.parse(mm)];
  final low = text.toLowerCase();
  if (low.contains(iso) || low.contains('$y/$mm/$dd') || low.contains('$dd/$mm/$y')) {
    return true;
  }
  final wordDate = RegExp(
    '(?:\\b0?$dInt\\b[\\s\\-\\/,]+$abbr[a-z]*[\\s\\-\\/,]+$y\\b)|'
    '(?:\\b$abbr[a-z]*[\\s\\-\\/,]+0?$dInt\\b[\\s\\-\\/,]+$y\\b)',
  );
  return wordDate.hasMatch(low);
}

Map<String, int> _latencySummary(List<int> msList) {
  if (msList.isEmpty) return {'p50': 0, 'p95': 0, 'max': 0, 'mean': 0};
  final sorted = [...msList]..sort();
  int pct(double p) =>
      sorted[((sorted.length - 1) * p).round().clamp(0, sorted.length - 1)];
  final sum = sorted.fold<int>(0, (a, b) => a + b);
  return {
    'p50': pct(0.50),
    'p95': pct(0.95),
    'max': sorted.last,
    'mean': (sum / sorted.length).round(),
  };
}

Map<String, dynamic> _newBucket() => {
  'count': 0,
  'allCore4Exact': 0,
  'provenanceAttached': 0,
  'fields': {
    for (final f in ['invoiceNumber', 'vendorName', 'amountCents', 'invoiceDate', 'poNumber', 'bankAccount'])
      f: {'hit': 0, 'total': 0, 'abstain': 0, 'inOcr': 0},
  },
  'absent': {
    'poNumber': {'correctEmpty': 0, 'total': 0, 'hallucinated': 0},
    'bankAccount': {'correctEmpty': 0, 'total': 0, 'hallucinated': 0},
  },
};

void _record(
  Map<String, dynamic> bucket,
  String field,
  bool hit,
  bool abstained,
  bool inOcr,
) {
  final fs = (bucket['fields'] as Map<String, dynamic>)[field] as Map<String, int>;
  fs['total'] = fs['total']! + 1;
  if (abstained) fs['abstain'] = fs['abstain']! + 1;
  if (inOcr) fs['inOcr'] = fs['inOcr']! + 1;
  if (hit) fs['hit'] = fs['hit']! + 1;
}

void _recordAbsent(Map<String, dynamic> bucket, String field, bool empty) {
  final ab = (bucket['absent'] as Map<String, dynamic>)[field] as Map<String, int>;
  ab['total'] = ab['total']! + 1;
  if (empty) {
    ab['correctEmpty'] = ab['correctEmpty']! + 1;
  } else {
    ab['hallucinated'] = ab['hallucinated']! + 1;
  }
}

void _printBucket(String label, Map<String, dynamic> b) {
  final n = b['count'] as int;
  stdout.writeln('\n=== $label (n=$n, allCore4Exact=${b['allCore4Exact']}/$n, prov=${b['provenanceAttached']}/$n) ===');
  final fields = b['fields'] as Map<String, dynamic>;
  for (final f in ['invoiceNumber', 'vendorName', 'amountCents', 'invoiceDate', 'poNumber', 'bankAccount']) {
    final m = fields[f] as Map<String, int>;
    if (m['total'] == 0) {
      stdout.writeln('  $f: N/A (0 annotated)');
      continue;
    }
    final pct = (100.0 * m['hit']! / m['total']!).toStringAsFixed(1);
    final ocrPct = (100.0 * m['inOcr']! / m['total']!).toStringAsFixed(1);
    final pass = (m['hit']! / m['total']!) >= 0.95 ? 'PASS' : 'FAIL';
    stdout.writeln('  $f: ${m['hit']}/${m['total']} ($pct%, abstain=${m['abstain']}, inOcr=${m['inOcr']}/${m['total']} $ocrPct%) [$pass]');
  }
  final absent = b['absent'] as Map<String, dynamic>;
  for (final f in ['poNumber', 'bankAccount']) {
    final ab = absent[f] as Map<String, int>;
    if (ab['total'] == 0) continue;
    final pct = (100.0 * ab['correctEmpty']! / ab['total']!).toStringAsFixed(1);
    final pass = (ab['correctEmpty']! / ab['total']!) >= 0.99 ? 'PASS' : 'FAIL';
    stdout.writeln('  $f (absent specificity): ${ab['correctEmpty']}/${ab['total']} ($pct%, hallucinated=${ab['hallucinated']}) [$pass]');
  }
}

void main(List<String> args) {
  if (args.length < 3) {
    stderr.writeln('Usage: dart tool/eval_track_b_holdout.dart <ocr_layout.json> <slice_index.json> <scores_out.json>');
    exitCode = 2;
    return;
  }

  final ocrJson = jsonDecode(File(args[0]).readAsStringSync()) as Map<String, dynamic>;
  final sliceJson = jsonDecode(File(args[1]).readAsStringSync()) as Map<String, dynamic>;
  final gtById = <String, Map<String, dynamic>>{
    for (final raw in (sliceJson['track_b_holdout'] as List))
      (raw as Map)['id'].toString(): Map<String, dynamic>.from(raw),
  };

  final overall = _newBucket();
  final byBg = <String, Map<String, dynamic>>{
    'white': _newBucket(),
    'color': _newBucket(),
  };
  final byTpl = <String, Map<String, dynamic>>{};
  final latencies = <int>[];
  final missByReason = <String, int>{};
  final sampleMisses = <Map<String, dynamic>>[];

  for (final raw in (ocrJson['results'] as List)) {
    final r = Map<String, dynamic>.from(raw as Map);
    final id = r['id'].toString();
    final meta = gtById[id];
    if (meta == null) continue;
    final gt = Map<String, dynamic>.from(meta['groundTruth'] as Map);
    final bg = meta['bgVariant'].toString();
    final tpl = meta['templateGroup'].toString();
    final tplBucket = byTpl.putIfAbsent(tpl, _newBucket);
    final bgBucket = byBg[bg]!;

    final text = r['extractedText']?.toString() ?? '';
    final layout = LayoutDocument.tryParse(r['layoutJson']?.toString());
    final ms = r['ms'] is num ? (r['ms'] as num).toInt() : 0;
    latencies.add(ms);

    final parsed = InvoiceParser.parse(
      EngineInput(fileName: r['sliceFile'].toString(), rawText: text, layout: layout),
    );

    for (final b in [overall, bgBucket, tplBucket]) {
      b['count'] = (b['count'] as int) + 1;
      if (parsed.fieldProvenance.isNotEmpty) {
        b['provenanceAttached'] = (b['provenanceAttached'] as int) + 1;
      }
    }

    final normTextAlnum = normAlnum(text);
    final normTextVendor = normVendor(text);
    final normTextSpaces = _normSpaces(text);
    final normTextAcct = normAccount(text);

    var core4Ok = true;
    var core4Count = 0;
    final missed = <String>[];

    void handlePresent(String f, bool hit, bool abstain, bool inOcr, Object? exp, Object? act) {
      for (final b in [overall, bgBucket, tplBucket]) {
        _record(b, f, hit, abstain, inOcr);
      }
      if (f != 'poNumber' && f != 'bankAccount') core4Count++;
      if (!hit) {
        if (f != 'poNumber' && f != 'bankAccount') core4Ok = false;
        final kind = inOcr ? 'parser' : 'ocr';
        final key = '$f:$kind';
        missByReason[key] = (missByReason[key] ?? 0) + 1;
        missed.add('$f($kind): exp="$exp" act="$act"');
      }
    }

    final expInv = gt['invoiceNumber']?.toString();
    if (expInv != null && expInv.trim().isNotEmpty) {
      final eN = normAlnum(expInv);
      final act = parsed.invoiceNumber;
      handlePresent('invoiceNumber', eN == normAlnum(act ?? ''), act == null || act.trim().isEmpty, eN.isNotEmpty && normTextAlnum.contains(eN), expInv, act);
    }

    final expVendor = gt['vendorName']?.toString();
    if (expVendor != null && expVendor.trim().isNotEmpty) {
      final eV = normVendor(expVendor);
      final act = parsed.vendorName;
      handlePresent('vendorName', act != null && eV == normVendor(act), act == null || act.trim().isEmpty, eV.isNotEmpty && (normTextVendor.contains(eV) || normTextSpaces.contains(eV)), expVendor, act);
    }

    final expAmt = gt['amountCents'] is num ? (gt['amountCents'] as num).toInt() : null;
    if (expAmt != null && expAmt > 0) {
      final act = parsed.amountCents;
      handlePresent('amountCents', act == expAmt, act <= 0, _amountInOcr(text, expAmt), expAmt, act);
    }

    final expDateRaw = gt['invoiceDate']?.toString();
    if (expDateRaw != null && expDateRaw.trim().isNotEmpty) {
      final eIso = normIsoDate(expDateRaw);
      final aIso = formatIso(parsed.invoiceDate);
      handlePresent('invoiceDate', eIso != null && aIso != null && eIso == aIso, aIso == null, eIso != null && _dateInOcr(text, eIso), eIso, aIso);
    }

    final expPo = gt['poNumber']?.toString();
    if (expPo != null && expPo.trim().isNotEmpty) {
      final ePo = normAlnum(expPo);
      final act = parsed.poNumber;
      handlePresent('poNumber', ePo == normAlnum(act ?? ''), act == null || act.trim().isEmpty, ePo.isNotEmpty && normTextAlnum.contains(ePo), expPo, act);
    } else {
      final empty = parsed.poNumber == null || parsed.poNumber!.trim().isEmpty;
      for (final b in [overall, bgBucket, tplBucket]) {
        _recordAbsent(b, 'poNumber', empty);
      }
    }

    final expBank = gt['bankAccount']?.toString();
    if (expBank != null && expBank.trim().isNotEmpty) {
      final eB = normAccount(expBank);
      final act = parsed.bankAccount;
      handlePresent('bankAccount', act != null && eB == normAccount(act), act == null || act.trim().isEmpty, eB.isNotEmpty && normTextAcct.contains(eB), expBank, act);
    } else {
      final empty = parsed.bankAccount == null || parsed.bankAccount!.trim().isEmpty;
      for (final b in [overall, bgBucket, tplBucket]) {
        _recordAbsent(b, 'bankAccount', empty);
      }
    }

    if (core4Count > 0 && core4Ok) {
      for (final b in [overall, bgBucket, tplBucket]) {
        b['allCore4Exact'] = (b['allCore4Exact'] as int) + 1;
      }
    }
    if (missed.isNotEmpty && sampleMisses.length < 20) {
      sampleMisses.add({'id': id, 'tpl': tpl, 'bg': bg, 'missed': missed});
    }
  }

  final lat = _latencySummary(latencies);
  final out = {
    'timestamp': ocrJson['timestamp'],
    'elapsedSec': ocrJson['elapsedSec'],
    'errorCount': ocrJson['errorCount'],
    'tesseractActive': ocrJson['tesseractActive'],
    'maxLayoutBytes': ocrJson['maxLayoutBytes'],
    'omittedCount': ocrJson['omittedCount'],
    'externalRequests': (ocrJson['externalRequests'] as List?)?.length ?? 0,
    'pageErrors': (ocrJson['pageErrors'] as List?)?.length ?? 0,
    'latencyMs': lat,
    'overall': overall,
    'byBg': byBg,
    'byTemplate': byTpl,
    'missByReason': missByReason,
    'sampleMisses': sampleMisses,
  };
  File(args[2]).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(out));

  stdout.writeln('LATENCY: p50=${lat['p50']}ms p95=${lat['p95']}ms max=${lat['max']}ms mean=${lat['mean']}ms');
  _printBucket('TRACK B HOLDOUT OVERALL', overall);
  _printBucket('white-bg', byBg['white']!);
  _printBucket('color-bg', byBg['color']!);

  stdout.writeln('\n=== MISS BREAKDOWN (field:ocr vs parser) ===');
  final sortedKeys = missByReason.keys.toList()..sort();
  for (final k in sortedKeys) {
    stdout.writeln('  $k: ${missByReason[k]}');
  }

  stdout.writeln('\n=== PER-TEMPLATE SUMMARY ===');
  final sortedTpls = byTpl.keys.toList()..sort();
  for (final tpl in sortedTpls) {
    final tb = byTpl[tpl]!;
    final fs = tb['fields'] as Map<String, dynamic>;
    String fmt(String f) {
      final m = fs[f] as Map<String, int>;
      if (m['total'] == 0) return 'N/A';
      return '${m['hit']}/${m['total']}(${(100.0 * m['hit']! / m['total']!).toStringAsFixed(0)}%)';
    }
    stdout.writeln(
      '  ${tpl.padRight(10)}: all4=${tb['allCore4Exact']}/${tb['count']} | '
      'inv=${fmt('invoiceNumber')} | vnd=${fmt('vendorName')} | '
      'amt=${fmt('amountCents')} | dt=${fmt('invoiceDate')} | '
      'po=${fmt('poNumber')} | bnk=${fmt('bankAccount')}',
    );
  }
}
