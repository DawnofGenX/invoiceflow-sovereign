import 'dart:convert';
import 'dart:io';

import 'package:invoiceflow_sovereign_server/src/engine/engine_types.dart';
import 'package:invoiceflow_sovereign_server/src/engine/parser.dart';

String? _normDate(String? s) {
  if (s == null || s.trim().isEmpty) return null;
  final raw = s.trim();
  final iso = DateTime.tryParse(raw);
  if (iso != null) {
    return '${iso.year.toString().padLeft(4, '0')}-${iso.month.toString().padLeft(2, '0')}-${iso.day.toString().padLeft(2, '0')}';
  }
  final m = RegExp(
    r'^(\d{1,2})[./-](\d{1,2})[./-](\d{2,4})$',
  ).firstMatch(raw);
  if (m != null) {
    final a = int.parse(m.group(1)!);
    final b = int.parse(m.group(2)!);
    var y = int.parse(m.group(3)!);
    if (y < 100) y += 2000;
    int month = a, day = b;
    if (a > 12 && b <= 12) {
      day = a;
      month = b;
    } else if (raw.contains('.') || raw.contains('-')) {
      day = a;
      month = b;
    }
    return '${y.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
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
  final dmy = RegExp(
    r'^(\d{1,2})[\s-]+([A-Za-z]{3,9}),?[\s-]+(\d{4})$',
  ).firstMatch(raw);
  if (dmy != null) {
    final mon = months[dmy.group(2)!.substring(0, 3).toLowerCase()];
    if (mon != null) {
      return '${dmy.group(3)}-${mon.toString().padLeft(2, '0')}-${int.parse(dmy.group(1)!).toString().padLeft(2, '0')}';
    }
  }
  final mdy = RegExp(
    r'^([A-Za-z]{3,9})\s+(\d{1,2}),?\s+(\d{4})$',
  ).firstMatch(raw);
  if (mdy != null) {
    final mon = months[mdy.group(1)!.substring(0, 3).toLowerCase()];
    if (mon != null) {
      return '${mdy.group(3)}-${mon.toString().padLeft(2, '0')}-${int.parse(mdy.group(2)!).toString().padLeft(2, '0')}';
    }
  }
  return raw.toLowerCase();
}

bool _vendorMatches(String expected, String? actual) {
  if (actual == null || actual.trim().isEmpty) return false;
  final e = expected
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9 ]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  final a = actual
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9 ]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (e.isEmpty || a.isEmpty) return false;
  if (a == e || a.contains(e) || e.contains(a)) return true;
  final eTokens = e.split(' ').where((t) => t.length >= 3).toSet();
  if (eTokens.isEmpty) return false;
  final hits = eTokens.where((t) => a.contains(t)).length;
  return hits / eTokens.length >= 0.6;
}

void main(List<String> args) {
  if (args.length < 3) {
    stderr.writeln(
      'Usage: dart tool/eval_real_bench.dart <ocr_raw.json> <ground_truth.json> <out.json>',
    );
    exitCode = 2;
    return;
  }
  final ocr =
      jsonDecode(File(args[0]).readAsStringSync()) as Map<String, dynamic>;
  final gt =
      jsonDecode(File(args[1]).readAsStringSync()) as Map<String, dynamic>;
  final gtByFile = <String, Map<String, dynamic>>{};
  for (final r in (gt['records'] as List)) {
    final m = Map<String, dynamic>.from(r as Map);
    gtByFile[m['file'].toString()] = m;
  }

  final totals = <String, Map<String, int>>{
    for (final k in [
      'invoiceNumber',
      'vendorName',
      'amountCents',
      'invoiceDate',
      'taxAmountCents',
      'poNumber',
    ])
      k: {'hit': 0, 'total': 0},
  };
  var hasCoreIdentity = 0;
  final items = <Map<String, dynamic>>[];

  for (final raw in (ocr['results'] as List)) {
    final r = Map<String, dynamic>.from(raw as Map);
    final file = r['file'].toString();
    final meta = gtByFile[file];
    if (meta == null) continue;
    final exp = Map<String, dynamic>.from(meta['groundTruth'] as Map);
    final text = r['extractedText']?.toString() ?? '';
    final parsed = InvoiceParser.parse(
      EngineInput(fileName: file, rawText: text),
    );

    final core =
        (parsed.invoiceNumber ?? '').trim().isNotEmpty &&
        parsed.amountCents > 0;
    if (core) hasCoreIdentity++;

    final checks = <String, dynamic>{};
    void score(
      String field,
      bool? hit,
      Object? expectedVal,
      Object? actualVal,
    ) {
      if (hit == null) return;
      totals[field]!['total'] = totals[field]!['total']! + 1;
      if (hit) totals[field]!['hit'] = totals[field]!['hit']! + 1;
      checks[field] = {
        'hit': hit,
        'expected': expectedVal,
        'actual': actualVal,
      };
    }

    final expInv = exp['invoiceNumber']?.toString();
    if (expInv != null && expInv.trim().isNotEmpty) {
      final hit = normAlnum(expInv) == normAlnum(parsed.invoiceNumber ?? '');
      score('invoiceNumber', hit, expInv, parsed.invoiceNumber);
    }
    final expVendor = exp['vendorName']?.toString();
    if (expVendor != null && expVendor.trim().isNotEmpty) {
      score(
        'vendorName',
        _vendorMatches(expVendor, parsed.vendorName),
        expVendor,
        parsed.vendorName,
      );
    }
    final expAmt = exp['amountCents'] is num
        ? (exp['amountCents'] as num).toInt()
        : null;
    if (expAmt != null && expAmt > 0) {
      score(
        'amountCents',
        (parsed.amountCents - expAmt).abs() <= 1,
        expAmt,
        parsed.amountCents,
      );
    }
    final expDate = exp['invoiceDate']?.toString();
    if (expDate != null && expDate.trim().isNotEmpty) {
      final eD = _normDate(expDate);
      final aD = parsed.invoiceDate == null
          ? null
          : '${parsed.invoiceDate!.year.toString().padLeft(4, '0')}-${parsed.invoiceDate!.month.toString().padLeft(2, '0')}-${parsed.invoiceDate!.day.toString().padLeft(2, '0')}';
      score('invoiceDate', eD != null && eD == aD, eD, aD);
    }
    final expTax = exp['taxAmountCents'] is num
        ? (exp['taxAmountCents'] as num).toInt()
        : null;
    if (expTax != null && expTax > 0) {
      final actTax = parsed.taxAmountCents ?? -1;
      score(
        'taxAmountCents',
        (actTax - expTax).abs() <= 1,
        expTax,
        parsed.taxAmountCents,
      );
    }
    final expPo = exp['poNumber']?.toString();
    if (expPo != null && expPo.trim().isNotEmpty) {
      score(
        'poNumber',
        normAlnum(expPo) == normAlnum(parsed.poNumber ?? ''),
        expPo,
        parsed.poNumber,
      );
    }

    items.add({
      'file': file,
      'ocrChars': text.length,
      'hasCoreIdentity': core,
      'parsed': {
        'invoiceNumber': parsed.invoiceNumber,
        'vendorName': parsed.vendorName,
        'amountCents': parsed.amountCents,
        'currency': parsed.currency,
        'invoiceDate': parsed.invoiceDate?.toIso8601String(),
        'taxAmountCents': parsed.taxAmountCents,
        'poNumber': parsed.poNumber,
        'bankName': parsed.bankName,
        'bankAccount': parsed.bankAccount,
        'lineItemsCount': parsed.lineItems.length,
      },
      'checks': checks,
      'preview': text.split(RegExp(r'\r?\n')).take(10).join('\n'),
    });
  }

  final report = {
    'dataset': gt['dataset'],
    'count': items.length,
    'hasCoreIdentity': hasCoreIdentity,
    'totals': totals,
    'items': items,
  };
  File(
    args[2],
  ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(report));

  stdout.writeln('Dataset: ${gt['dataset']} (n=${items.length})');
  stdout.writeln('hasCoreIdentity: $hasCoreIdentity/${items.length}');
  for (final e in totals.entries) {
    final t = e.value['total']!;
    final h = e.value['hit']!;
    if (t == 0) continue;
    final pct = (100 * h / t).toStringAsFixed(1);
    stdout.writeln('  ${e.key}: $h/$t ($pct%)');
  }
  stdout.writeln('\nSample failures (first 4):');
  var shown = 0;
  for (final it in items) {
    final checks = it['checks'] as Map<String, dynamic>;
    final missed = checks.entries
        .where((e) => (e.value as Map)['hit'] == false)
        .toList();
    if (missed.isEmpty) continue;
    stdout.writeln('--- ${it['file']} (chars=${it['ocrChars']}) ---');
    stdout.writeln(
      '  Missed: ${missed.map((e) => '${e.key}: exp=${e.value['expected']} act=${e.value['actual']}').join(' | ')}',
    );
    stdout.writeln(
      '  OCR top lines: ${(it['preview'] as String).replaceAll('\n', ' / ')}',
    );
    shown++;
    if (shown >= 4) break;
  }
}
