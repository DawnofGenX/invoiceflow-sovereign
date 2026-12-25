import 'dart:convert';
import 'dart:io';

import 'package:invoiceflow_sovereign_server/src/engine/engine_types.dart';
import 'package:invoiceflow_sovereign_server/src/engine/parser.dart';

/// Strict per-field, per-track scorer implementing the locked acceptance gate
/// from `.scratch/accuracy-95/issues/04-lock-b2b-benchmark-and-acceptance-gate.md`.
///
/// No cross-track or cross-field averaging. Abstaining counts as a miss when
/// ground truth is present; unannotated (`null`) ground-truth fields are
/// excluded (`N/A`).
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
  final s = raw.trim();
  final iso = DateTime.tryParse(s);
  if (iso != null) {
    return '${iso.year.toString().padLeft(4, '0')}-'
        '${iso.month.toString().padLeft(2, '0')}-'
        '${iso.day.toString().padLeft(2, '0')}';
  }
  const months = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };
  final dmyWord = RegExp(
    r'^(\d{1,2})[\s\-\/\.]+([A-Za-z]{3,9}),?[\s\-\/\.]+(\d{4})$',
  ).firstMatch(s);
  if (dmyWord != null) {
    final mon = months[dmyWord.group(2)!.substring(0, 3).toLowerCase()];
    final d = int.tryParse(dmyWord.group(1)!);
    final y = int.tryParse(dmyWord.group(3)!);
    if (mon != null && d != null && y != null) {
      return '${y.toString().padLeft(4, '0')}-'
          '${mon.toString().padLeft(2, '0')}-'
          '${d.toString().padLeft(2, '0')}';
    }
  }
  final mdyWord = RegExp(
    r'^([A-Za-z]{3,9})\s+(\d{1,2}),?\s+(\d{4})$',
  ).firstMatch(s);
  if (mdyWord != null) {
    final mon = months[mdyWord.group(1)!.substring(0, 3).toLowerCase()];
    final d = int.tryParse(mdyWord.group(2)!);
    final y = int.tryParse(mdyWord.group(3)!);
    if (mon != null && d != null && y != null) {
      return '${y.toString().padLeft(4, '0')}-'
          '${mon.toString().padLeft(2, '0')}-'
          '${d.toString().padLeft(2, '0')}';
    }
  }
  final numM = RegExp(r'^(\d{1,2})([./-])(\d{1,2})\2(\d{2,4})$').firstMatch(s);
  if (numM != null) {
    final a = int.parse(numM.group(1)!);
    final sep = numM.group(2)!;
    final b = int.parse(numM.group(3)!);
    var y = int.parse(numM.group(4)!);
    if (y < 100) y += 2000;
    int m = a, d = b;
    if (a > 12 && b <= 12) {
      d = a;
      m = b;
    } else if (sep == '.' || sep == '-') {
      d = a;
      m = b;
    }
    return '${y.toString().padLeft(4, '0')}-'
        '${m.toString().padLeft(2, '0')}-'
        '${d.toString().padLeft(2, '0')}';
  }
  return s.toLowerCase();
}

String? formatIso(DateTime? dt) => dt == null
    ? null
    : '${dt.year.toString().padLeft(4, '0')}-'
          '${dt.month.toString().padLeft(2, '0')}-'
          '${dt.day.toString().padLeft(2, '0')}';

String _normSpaces(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

bool _amountInOcr(String text, int amountCents) {
  final fixed = (amountCents / 100.0).toStringAsFixed(2);
  if (text.contains(fixed)) return true;
  final parts = fixed.split('.');
  final whole = parts[0];
  final dec = parts[1];
  if (whole.length > 3) {
    final buf = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buf.write(',');
      buf.write(whole[i]);
    }
    final us = '$buf.$dec';
    if (text.contains(us)) return true;
    final sp = '${buf.toString().replaceAll(',', ' ')}.$dec';
    if (text.contains(sp)) return true;
    final spComma = '${buf.toString().replaceAll(',', ' ')},$dec';
    if (text.contains(spComma)) return true;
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
  final mInt = int.parse(mm).toString();
  const monAbbr = [
    '',
    'jan',
    'feb',
    'mar',
    'apr',
    'may',
    'jun',
    'jul',
    'aug',
    'sep',
    'oct',
    'nov',
    'dec',
  ];
  final abbr = monAbbr[int.parse(mm)];
  final low = text.toLowerCase();
  if (low.contains(iso) ||
      low.contains('$y/$mm/$dd') ||
      low.contains('$y.$mm.$dd')) {
    return true;
  }
  if (low.contains('$dd/$mm/$y') ||
      low.contains('$mm/$dd/$y') ||
      low.contains('$dInt/$mInt/$y') ||
      low.contains('$mInt/$dInt/$y') ||
      low.contains('$dd-$mm-$y') ||
      low.contains('$dd.$mm.$y')) {
    return true;
  }
  // e.g. "12-Mar-2009", "Mar 12, 2009", "12 March 2009"
  final wordDate = RegExp(
    '(?:\\b0?$dInt\\b[\\s\\-\\/,]+$abbr[a-z]*[\\s\\-\\/,]+$y\\b)|'
    '(?:\\b$abbr[a-z]*[\\s\\-\\/,]+0?$dInt\\b[\\s\\-\\/,]+$y\\b)',
  );
  return wordDate.hasMatch(low);
}

Map<String, int> _latencySummary(List<int> msList) {
  if (msList.isEmpty) return {'p50': 0, 'p95': 0, 'max': 0, 'mean': 0};
  final sorted = [...msList]..sort();
  int pct(double p) {
    final idx = ((sorted.length - 1) * p).round();
    return sorted[idx.clamp(0, sorted.length - 1)];
  }
  final sum = sorted.fold<int>(0, (a, b) => a + b);
  return {
    'p50': pct(0.50),
    'p95': pct(0.95),
    'max': sorted.last,
    'mean': (sum / sorted.length).round(),
  };
}

void main(List<String> args) {
  if (args.length < 3) {
    stderr.writeln(
      'Usage: dart tool/eval_b2b_bench.dart <baseline_ocr.json> <slice_index.json> <scores_out.json>',
    );
    exitCode = 2;
    return;
  }

  final ocrJson =
      jsonDecode(File(args[0]).readAsStringSync()) as Map<String, dynamic>;
  final sliceJson =
      jsonDecode(File(args[1]).readAsStringSync()) as Map<String, dynamic>;

  final gtByKey = <String, Map<String, dynamic>>{};
  for (final track in ['track_a_dev', 'track_b_val']) {
    for (final raw in (sliceJson[track] as List? ?? const [])) {
      final m = Map<String, dynamic>.from(raw as Map);
      gtByKey['$track::${m['id']}'] = m;
    }
  }

  const coreFields = [
    'invoiceNumber',
    'vendorName',
    'amountCents',
    'invoiceDate',
    'poNumber',
    'bankAccount',
  ];

  final perTrack = <String, Map<String, dynamic>>{};
  final latencies = <String, List<int>>{};
  for (final track in ['track_a_dev', 'track_b_val']) {
    latencies[track] = [];
    perTrack[track] = {
      'count': 0,
      'fields': {
        for (final f in coreFields)
          f: {'hit': 0, 'total': 0, 'abstain': 0, 'inOcr': 0},
      },
      'allPresentExact': 0,
      'allCore4Exact': 0,
      'provenanceAttached': 0,
      'latencyMs': <String, int>{},
      'sampleMisses': <Map<String, dynamic>>[],
    };
  }

  for (final raw in (ocrJson['results'] as List)) {
    final r = Map<String, dynamic>.from(raw as Map);
    final track = r['track'].toString();
    final id = r['id'].toString();
    final meta = gtByKey['$track::$id'];
    if (meta == null) continue;

    final gt = Map<String, dynamic>.from(meta['groundTruth'] as Map);
    final text = r['extractedText']?.toString() ?? '';
    final ms = r['ms'] is num ? (r['ms'] as num).toInt() : 0;
    latencies[track]?.add(ms);
    final normTextAlnum = normAlnum(text);
    final normTextVendor = normVendor(text);
    final normTextSpaces = _normSpaces(text);
    final normTextAcct = normAccount(text);
    final parsed = InvoiceParser.parse(
      EngineInput(
        fileName: r['sliceFile'].toString(),
        rawText: text,
        layout: LayoutDocument.tryParse(r['layoutJson']?.toString()),
      ),
    );

    final stats = perTrack[track]!;
    stats['count'] = (stats['count'] as int) + 1;
    if (parsed.fieldProvenance.isNotEmpty) {
      stats['provenanceAttached'] = (stats['provenanceAttached'] as int) + 1;
    }
    final fieldStats = stats['fields'] as Map<String, dynamic>;

    final missedList = <String>[];
    final missedDetails = <Map<String, dynamic>>[];
    var allPresentHit = true;
    var core4Hit = true;
    var core4Count = 0;

    void checkField(
      String field,
      bool? expectedPresent,
      bool hit,
      bool abstained,
      bool inOcr,
      Object? expVal,
      Object? actVal,
    ) {
      if (expectedPresent != true) return;
      final fs = fieldStats[field] as Map<String, int>;
      fs['total'] = fs['total']! + 1;
      if (abstained) fs['abstain'] = fs['abstain']! + 1;
      if (inOcr) fs['inOcr'] = fs['inOcr']! + 1;
      if (hit) {
        fs['hit'] = fs['hit']! + 1;
      } else {
        allPresentHit = false;
        if (field == 'invoiceNumber' ||
            field == 'vendorName' ||
            field == 'amountCents' ||
            field == 'invoiceDate') {
          core4Hit = false;
        }
        missedList.add('$field(inOcr=$inOcr): exp="$expVal" act="$actVal"');
        missedDetails.add({
          'field': field,
          'inOcr': inOcr,
          'abstained': abstained,
          'expected': expVal,
          'actual': actVal,
        });
      }
      if (field == 'invoiceNumber' ||
          field == 'vendorName' ||
          field == 'amountCents' ||
          field == 'invoiceDate') {
        core4Count++;
      }
    }

    final expInv = gt['invoiceNumber']?.toString();
    if (expInv != null && expInv.trim().isNotEmpty) {
      final act = parsed.invoiceNumber;
      final eNorm = normAlnum(expInv);
      checkField(
        'invoiceNumber',
        true,
        eNorm == normAlnum(act ?? ''),
        act == null || act.trim().isEmpty,
        eNorm.isNotEmpty && normTextAlnum.contains(eNorm),
        expInv,
        act,
      );
    }

    final expVendor = gt['vendorName']?.toString();
    if (expVendor != null && expVendor.trim().isNotEmpty) {
      final act = parsed.vendorName;
      final eVendor = normVendor(expVendor);
      checkField(
        'vendorName',
        true,
        act != null && eVendor == normVendor(act),
        act == null || act.trim().isEmpty,
        eVendor.isNotEmpty &&
            (normTextVendor.contains(eVendor) || normTextSpaces.contains(eVendor)),
        expVendor,
        act,
      );
    }

    final expAmt = gt['amountCents'] is num
        ? (gt['amountCents'] as num).toInt()
        : null;
    if (expAmt != null && expAmt > 0) {
      final act = parsed.amountCents;
      checkField(
        'amountCents',
        true,
        act == expAmt, // exact cent match, zero tolerance
        act <= 0,
        _amountInOcr(text, expAmt),
        expAmt,
        act,
      );
    }

    final expDateRaw = gt['invoiceDate']?.toString();
    if (expDateRaw != null && expDateRaw.trim().isNotEmpty) {
      final eIso = normIsoDate(expDateRaw);
      final aIso = formatIso(parsed.invoiceDate);
      checkField(
        'invoiceDate',
        true,
        eIso != null && aIso != null && eIso == aIso,
        aIso == null,
        eIso != null && _dateInOcr(text, eIso),
        eIso,
        aIso,
      );
    }

    final expPo = gt['poNumber']?.toString();
    if (expPo != null && expPo.trim().isNotEmpty) {
      final act = parsed.poNumber;
      final ePo = normAlnum(expPo);
      checkField(
        'poNumber',
        true,
        ePo == normAlnum(act ?? ''),
        act == null || act.trim().isEmpty,
        ePo.isNotEmpty && normTextAlnum.contains(ePo),
        expPo,
        act,
      );
    }

    final expBank = gt['bankAccount']?.toString();
    if (expBank != null && expBank.trim().isNotEmpty) {
      final act = parsed.bankAccount;
      final eBank = normAccount(expBank);
      checkField(
        'bankAccount',
        true,
        act != null && eBank == normAccount(act),
        act == null || act.trim().isEmpty,
        eBank.isNotEmpty && normTextAcct.contains(eBank),
        expBank,
        act,
      );
    }

    if (allPresentHit && missedList.isEmpty) {
      stats['allPresentExact'] = (stats['allPresentExact'] as int) + 1;
    }
    if (core4Count > 0 && core4Hit) {
      stats['allCore4Exact'] = (stats['allCore4Exact'] as int) + 1;
    }
    final misses = stats['sampleMisses'] as List<Map<String, dynamic>>;
    if (missedList.isNotEmpty && misses.length < 12) {
      misses.add({
        'id': id,
        'templateGroup': r['templateGroup'],
        'ocrChars': text.length,
        'ocrError': r['error'],
        'missed': missedList,
        'missedDetails': missedDetails,
        'preview': text.split(RegExp(r'\r?\n')).take(10).join(' / '),
      });
    }
  }

  for (final track in ['track_a_dev', 'track_b_val']) {
    perTrack[track]!['latencyMs'] = _latencySummary(latencies[track]!);
  }

  File(args[2]).writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'timestamp': ocrJson['timestamp'],
      'externalRequests': (ocrJson['externalRequests'] as List?)?.length ?? 0,
      'pageErrors': (ocrJson['pageErrors'] as List?)?.length ?? 0,
      'tracks': perTrack,
    }),
  );

  for (final entry in perTrack.entries) {
    final track = entry.key;
    final st = entry.value;
    final n = st['count'] as int;
    final lat = st['latencyMs'] as Map<String, int>;
    stdout.writeln(
      '\n=== $track (n=$n, allCore4Exact=${st['allCore4Exact']}/$n, '
      'provenance=${st['provenanceAttached']}/$n, '
      'latency p50=${lat['p50']}ms p95=${lat['p95']}ms max=${lat['max']}ms) ===',
    );
    final fs = st['fields'] as Map<String, dynamic>;
    for (final f in coreFields) {
      final m = fs[f] as Map<String, int>;
      if (m['total'] == 0) {
        stdout.writeln('  $f: N/A (0 annotated)');
        continue;
      }
      final pct = (100.0 * m['hit']! / m['total']!).toStringAsFixed(1);
      final ocrPct = (100.0 * m['inOcr']! / m['total']!).toStringAsFixed(1);
      final pass = (m['hit']! / m['total']!) >= 0.95 ? 'PASS' : 'FAIL';
      stdout.writeln(
        '  $f: ${m['hit']}/${m['total']} ($pct%, abstain=${m['abstain']}, '
        'inOcr=${m['inOcr']}/${m['total']} $ocrPct%) [$pass]',
      );
    }
    for (final miss in (st['sampleMisses'] as List).take(5)) {
      final mm = miss as Map<String, dynamic>;
      stdout.writeln(
        '  - MISS ${mm['id']} (tpl=${mm['templateGroup']}, ${mm['ocrChars']}ch): ${(mm['missed'] as List).join(' | ')}',
      );
    }
  }
}
