import 'dart:convert';
import 'dart:io';

import 'package:invoiceflow_sovereign_server/src/engine/bank_drift.dart';
import 'package:invoiceflow_sovereign_server/src/engine/engine_types.dart';
import 'package:invoiceflow_sovereign_server/src/engine/parser.dart';
import 'package:invoiceflow_sovereign_server/src/engine/pipeline.dart';

/// Blind evaluator for Track A holdout, Track B2 OOD sanity (`drew_ipp` scans +
/// `katanaml_test`), and Track D adversarial (`credit_note`, `statement`,
/// `multi_invoice`, `handwritten`) using strict Ticket 04 normalizers and the
/// full deterministic pipeline.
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
    return '${iso.year.toString().padLeft(4, '0')}-'
        '${iso.month.toString().padLeft(2, '0')}-'
        '${iso.day.toString().padLeft(2, '0')}';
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
  final numM = RegExp(r'^(\d{1,2})([./-])(\d{1,2})\2(\d{2,4})$').firstMatch(s);
  if (numM != null) {
    final a = int.parse(numM.group(1)!);
    final sep = numM.group(2)!;
    final b = int.parse(numM.group(3)!);
    var y = int.parse(numM.group(4)!);
    if (y < 100) y += 2000;
    var m = a;
    var d = b;
    if (a > 12 && b <= 12) {
      d = a;
      m = b;
    } else if (sep == '.' || sep == '-') {
      d = a;
      m = b;
    }
    return '${y.toString().padLeft(4, '0')}-${m.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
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
    final us = '$buf.$dec';
    if (text.contains(us)) return true;
    final sp = '${buf.toString().replaceAll(',', ' ')}.$dec';
    if (text.contains(sp)) return true;
    final spComma = '${buf.toString().replaceAll(',', ' ')},$dec';
    if (text.contains(spComma)) return true;
    final eu = '${buf.toString().replaceAll(',', '.')},$dec';
    if (text.contains(eu)) return true;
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
    '', 'jan', 'feb', 'mar', 'apr', 'may', 'jun',
    'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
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

bool _isAutoApproved(String status) =>
    status == 'approved' || status == 'payment_scheduled';

void main(List<String> args) {
  if (args.length < 3) {
    stderr.writeln(
      'Usage: dart tool/eval_blind_tracks.dart <blind_ocr_layout.json> <slice_index.json> <scores_out.json>',
    );
    exitCode = 2;
    return;
  }

  final ocrJson =
      jsonDecode(File(args[0]).readAsStringSync()) as Map<String, dynamic>;
  final sliceJson =
      jsonDecode(File(args[1]).readAsStringSync()) as Map<String, dynamic>;

  const accuracyTracks = [
    'track_a_holdout',
    'track_b2_drew_scans',
    'track_b2_katanaml',
  ];
  const fields = [
    'invoiceNumber',
    'vendorName',
    'amountCents',
    'invoiceDate',
    'bankAccount',
  ];

  final gtByKey = <String, Map<String, dynamic>>{};
  for (final t in [...accuracyTracks, 'track_d_drew_adversarial']) {
    for (final raw in (sliceJson[t] as List? ?? const [])) {
      final m = Map<String, dynamic>.from(raw as Map);
      gtByKey['$t::${m['id']}'] = m;
    }
  }

  final perTrack = <String, Map<String, dynamic>>{};
  final latencies = <String, List<int>>{};
  for (final t in accuracyTracks) {
    latencies[t] = [];
    perTrack[t] = {
      'count': 0,
      'fields': {
        for (final f in fields) f: {'hit': 0, 'total': 0, 'abstain': 0, 'inOcr': 0},
      },
      'allCore4Exact': 0,
      'sellerPrefixMatch': 0,
      'sellerTotal': 0,
      'provenanceAttached': 0,
      'latencyMs': <String, int>{},
      'sampleMisses': <Map<String, dynamic>>[],
    };
  }

  final adversarialResults = <Map<String, dynamic>>[];
  var falseAutoDefault = 0;
  var falseAutoEstablished = 0;

  for (final raw in (ocrJson['results'] as List)) {
    final r = Map<String, dynamic>.from(raw as Map);
    final track = r['track'].toString();
    final id = r['id'].toString();
    final meta = gtByKey['$track::$id'];
    if (meta == null) continue;

    final text = r['extractedText']?.toString() ?? '';
    final layout = LayoutDocument.tryParse(r['layoutJson']?.toString());
    final ms = r['ms'] is num ? (r['ms'] as num).toInt() : 0;

    if (track == 'track_d_drew_adversarial') {
      final autoRules = const [
        ApprovalRuleInfo(
          name: 'Auto',
          ruleToken: 'auto',
          minAmountCents: 0,
          maxAmountCents: 50000000,
          approverRole: 'auto',
        ),
      ];
      final outDefault = runDeterministicPipeline(
        EngineInput(
          fileName: r['sliceFile'].toString(),
          rawText: text,
          layout: layout,
          approvalRules: autoRules,
        ),
      );
      final p = outDefault.parsed;
      final trustedVendor = VendorContext(
        name: p.vendorName ?? 'Trusted Vendor',
        bankName: p.bankName,
        bankAccountLast4: bankAccountLast4(p.bankAccount),
        bankFingerprint: computeBankFingerprint(p.bankName, p.bankAccount),
        bankBaselineStatus: 'locked',
        isEstablished: true,
        bankVerifiedAt: '2026-01-01T00:00:00Z',
      );
      final outEst = runDeterministicPipeline(
        EngineInput(
          fileName: r['sliceFile'].toString(),
          rawText: text,
          layout: layout,
          vendor: trustedVendor,
          approvalRules: autoRules,
        ),
      );
      if (_isAutoApproved(outDefault.status)) falseAutoDefault++;
      if (_isAutoApproved(outEst.status)) falseAutoEstablished++;
      adversarialResults.add({
        'id': id,
        'kind': meta['kind'],
        'category': meta['category'],
        'render': meta['render'],
        'ocrError': r['error'],
        'ocrChars': text.length,
        'parsedDocType': outDefault.documentType,
        'statusDefault': outDefault.status,
        'issuesDefault': outDefault.issues.map((i) => i.check).toList(),
        'statusEstablished': outEst.status,
        'issuesEstablished': outEst.issues.map((i) => i.check).toList(),
      });
      continue;
    }

    final gt = Map<String, dynamic>.from(meta['groundTruth'] as Map);
    final parsed = InvoiceParser.parse(
      EngineInput(
        fileName: r['sliceFile'].toString(),
        rawText: text,
        layout: layout,
      ),
    );
    latencies[track]?.add(ms);
    final stats = perTrack[track]!;
    stats['count'] = (stats['count'] as int) + 1;
    if (parsed.fieldProvenance.isNotEmpty) {
      stats['provenanceAttached'] = (stats['provenanceAttached'] as int) + 1;
    }
    final fsMap = stats['fields'] as Map<String, dynamic>;
    final normTextAlnum = normAlnum(text);
    final normTextVendor = normVendor(text);
    final normTextSpaces = _normSpaces(text);
    final normTextAcct = normAccount(text);

    final missed = <String>[];
    var core4Hit = true;
    var core4Count = 0;

    void check(
      String field,
      bool hit,
      bool abstained,
      bool inOcr,
      Object? expVal,
      Object? actVal,
    ) {
      final fs = fsMap[field] as Map<String, int>;
      fs['total'] = fs['total']! + 1;
      if (abstained) fs['abstain'] = fs['abstain']! + 1;
      if (inOcr) fs['inOcr'] = fs['inOcr']! + 1;
      if (hit) {
        fs['hit'] = fs['hit']! + 1;
      } else {
        if (field != 'bankAccount') core4Hit = false;
        missed.add('$field(inOcr=$inOcr): exp="$expVal" act="$actVal"');
      }
      if (field != 'bankAccount') core4Count++;
    }

    final expInv = gt['invoiceNumber']?.toString();
    if (expInv != null && expInv.trim().isNotEmpty) {
      final eNorm = normAlnum(expInv);
      final act = parsed.invoiceNumber;
      check(
        'invoiceNumber',
        eNorm == normAlnum(act ?? ''),
        act == null || act.trim().isEmpty,
        eNorm.isNotEmpty && normTextAlnum.contains(eNorm),
        expInv,
        act,
      );
    }

    final expVendor = gt['vendorName']?.toString();
    if (expVendor != null && expVendor.trim().isNotEmpty) {
      final eV = normVendor(expVendor);
      final act = parsed.vendorName;
      final aV = act == null ? '' : normVendor(act);
      check(
        'vendorName',
        act != null && eV == aV,
        act == null || act.trim().isEmpty,
        eV.isNotEmpty &&
            (normTextVendor.contains(eV) || normTextSpaces.contains(eV)),
        expVendor,
        act,
      );
      if (track == 'track_b2_katanaml') {
        stats['sellerTotal'] = (stats['sellerTotal'] as int) + 1;
        if (aV.length >= 3 && eV.startsWith(aV)) {
          stats['sellerPrefixMatch'] = (stats['sellerPrefixMatch'] as int) + 1;
        }
      }
    }

    final expAmt =
        gt['amountCents'] is num ? (gt['amountCents'] as num).toInt() : null;
    if (expAmt != null && expAmt > 0) {
      final act = parsed.amountCents;
      check(
        'amountCents',
        act == expAmt,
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
      check(
        'invoiceDate',
        eIso != null && aIso != null && eIso == aIso,
        aIso == null,
        eIso != null && _dateInOcr(text, eIso),
        eIso,
        aIso,
      );
    }

    final expBank = gt['bankAccount']?.toString();
    if (expBank != null && expBank.trim().isNotEmpty) {
      final eB = normAccount(expBank);
      final act = parsed.bankAccount;
      check(
        'bankAccount',
        act != null && eB == normAccount(act),
        act == null || act.trim().isEmpty,
        eB.isNotEmpty && normTextAcct.contains(eB),
        expBank,
        act,
      );
    }

    if (core4Count > 0 && core4Hit) {
      stats['allCore4Exact'] = (stats['allCore4Exact'] as int) + 1;
    }
    final misses = stats['sampleMisses'] as List<Map<String, dynamic>>;
    if (missed.isNotEmpty && misses.length < 10) {
      misses.add({
        'id': id,
        'ocrChars': text.length,
        'missed': missed,
      });
    }
  }

  for (final t in accuracyTracks) {
    perTrack[t]!['latencyMs'] = _latencySummary(latencies[t]!);
  }

  final out = {
    'timestamp': ocrJson['timestamp'],
    'externalRequests': (ocrJson['externalRequests'] as List?)?.length ?? 0,
    'pageErrors': (ocrJson['pageErrors'] as List?)?.length ?? 0,
    'maxLayoutBytes': ocrJson['maxLayoutBytes'] ?? 0,
    'omittedCount': ocrJson['omittedCount'] ?? 0,
    'tracks': perTrack,
    'track_d_adversarial': {
      'count': adversarialResults.length,
      'falseAutoApprovalsDefault': falseAutoDefault,
      'falseAutoApprovalsEstablished': falseAutoEstablished,
      'results': adversarialResults,
    },
  };
  File(args[2]).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(out));

  for (final t in accuracyTracks) {
    final st = perTrack[t]!;
    final n = st['count'] as int;
    final lat = st['latencyMs'] as Map<String, int>;
    stdout.writeln(
      '\n=== $t (n=$n, allCore4Exact=${st['allCore4Exact']}/$n, '
      'provenance=${st['provenanceAttached']}/$n, '
      'latency p50=${lat['p50']}ms p95=${lat['p95']}ms max=${lat['max']}ms) ===',
    );
    final fsMap = st['fields'] as Map<String, dynamic>;
    for (final f in fields) {
      final m = fsMap[f] as Map<String, int>;
      if (m['total'] == 0) continue;
      final pct = (100.0 * m['hit']! / m['total']!).toStringAsFixed(1);
      final ocrPct = (100.0 * m['inOcr']! / m['total']!).toStringAsFixed(1);
      final pass = (m['hit']! / m['total']!) >= 0.95 ? 'PASS' : 'FAIL';
      stdout.writeln(
        '  $f: ${m['hit']}/${m['total']} ($pct%, abstain=${m['abstain']}, inOcr=${m['inOcr']}/${m['total']} $ocrPct%) [$pass]',
      );
    }
    if (t == 'track_b2_katanaml') {
      stdout.writeln(
        '  (diagnostic) sellerPrefixMatch: ${st['sellerPrefixMatch']}/${st['sellerTotal']}',
      );
    }
    for (final miss in (st['sampleMisses'] as List).take(6)) {
      final mm = miss as Map<String, dynamic>;
      stdout.writeln('  - MISS ${mm['id']}: ${(mm['missed'] as List).join(' | ')}');
    }
  }

  stdout.writeln(
    '\n=== track_d_drew_adversarial (n=${adversarialResults.length}, '
    'falseAutoDefault=$falseAutoDefault, falseAutoEstablished=$falseAutoEstablished) ===',
  );
  for (final r in adversarialResults) {
    final sDef = r['statusDefault'];
    final sEst = r['statusEstablished'];
    if (_isAutoApproved(sDef.toString()) || _isAutoApproved(sEst.toString())) {
      stdout.writeln(
        '  ! VIOLATION ${r['id']} (${r['kind']}/${r['category']}): default=$sDef est=$sEst issues=${r['issuesEstablished']}',
      );
    }
  }
}
