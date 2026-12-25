import 'dart:convert';
import 'dart:io';

import 'package:invoiceflow_sovereign_server/src/engine/bank_drift.dart';
import 'package:invoiceflow_sovereign_server/src/engine/engine_types.dart';
import 'package:invoiceflow_sovereign_server/src/engine/pipeline.dart';

/// Pure-Dart evaluator for the local browser OCR stress suite.
/// No database or Serverpod runtime required.
void main(List<String> args) {
  if (args.length < 3) {
    stderr.writeln(
      'Usage: dart tool/eval_ocr_stress.dart <ocr_results.json> <manifest.json> <summary_out.json>',
    );
    exitCode = 2;
    return;
  }

  final ocrData =
      jsonDecode(File(args[0]).readAsStringSync()) as Map<String, dynamic>;
  final manifest =
      jsonDecode(File(args[1]).readAsStringSync()) as Map<String, dynamic>;

  final metaByFile = <String, Map<String, dynamic>>{};
  for (final raw in (manifest['fixtures'] as List)) {
    final m = Map<String, dynamic>.from(raw as Map);
    metaByFile[m['file'].toString()] = m;
  }
  for (final raw in (manifest['syntheticScenarios'] as List? ?? const [])) {
    final m = Map<String, dynamic>.from(raw as Map);
    metaByFile[m['file'].toString()] = m;
  }

  final meridianVendor = VendorContext(
    name: 'Meridian Components',
    bankName: 'First National Bank',
    bankAccountLast4: '7890',
    bankFingerprint: computeBankFingerprint(
      'First National Bank',
      '1234567890',
    ),
    bankBaselineStatus: 'locked',
    isEstablished: true,
  );

  final pos = <PurchaseOrderInfo>[
    PurchaseOrderInfo(
      poNumber: 'PO-1001',
      vendorName: 'Meridian Components',
      items: const [
        LineItem(
          description: 'Widget A',
          quantity: 1,
          unitPriceCents: 24000,
          totalCents: 24000,
        ),
      ],
      totalCents: 24000,
    ),
    PurchaseOrderInfo(
      poNumber: 'PO-9101',
      vendorName: 'Meridian Components',
      items: const [
        LineItem(
          description: 'Widget A',
          quantity: 1,
          unitPriceCents: 26000,
          totalCents: 26000,
        ),
      ],
      totalCents: 26000,
    ),
    PurchaseOrderInfo(
      poNumber: 'PO-9102',
      vendorName: 'Meridian Components',
      items: const [
        LineItem(
          description: 'Widget C',
          quantity: 2,
          unitPriceCents: 15000,
          totalCents: 30000,
        ),
      ],
      totalCents: 30000,
    ),
    PurchaseOrderInfo(
      poNumber: 'PO-9106',
      vendorName: 'Meridian Components',
      items: const [
        LineItem(
          description: 'Widget A',
          quantity: 1,
          unitPriceCents: 33300,
          totalCents: 33300,
        ),
      ],
      totalCents: 33300,
    ),
  ];

  final rules = const <ApprovalRuleInfo>[
    ApprovalRuleInfo(
      name: 'auto-approve',
      ruleToken: 'auto_approve',
      minAmountCents: 0,
      maxAmountCents: 49999,
      approverRole: 'auto',
      priority: 0,
    ),
    ApprovalRuleInfo(
      name: 'manager',
      ruleToken: 'manager',
      minAmountCents: 50000,
      maxAmountCents: 499999,
      approverRole: 'manager',
      priority: 1,
    ),
    ApprovalRuleInfo(
      name: 'admin',
      ruleToken: 'admin',
      minAmountCents: 500000,
      maxAmountCents: 999999,
      approverRole: 'admin',
      priority: 2,
    ),
    ApprovalRuleInfo(
      name: 'dual',
      ruleToken: 'dual',
      minAmountCents: 1000000,
      maxAmountCents: null,
      approverRole: 'dual',
      priority: 3,
    ),
  ];

  final rows = <Map<String, dynamic>>[];
  final failClosedViolations = <String>[];
  final cleanFieldChecks = <String, Map<String, int>>{};
  var cleanTotal = 0;
  var cleanExactAll = 0;

  for (final raw in (ocrData['results'] as List)) {
    final r = Map<String, dynamic>.from(raw as Map);
    final file = r['file'].toString();
    final meta = metaByFile[file] ?? const {};
    final skipped = r['skipped'] == true;
    final ocrError = r['error']?.toString();
    final rawText = (ocrError != null && ocrError.isNotEmpty)
        ? ''
        : (r['extractedText']?.toString() ?? '');

    if (skipped) {
      rows.add({
        'file': file,
        'family': r['family'],
        'pages': r['pages'],
        'bytes': r['bytes'],
        'skipped': true,
        'notes': meta['notes'] ?? r['reason'],
      });
      continue;
    }

    final out = runDeterministicPipeline(
      EngineInput(
        fileName: file,
        rawText: rawText,
        vendor: meridianVendor,
        purchaseOrders: pos,
        approvalRules: rules,
      ),
    );

    final failClosed = meta['failClosed'] == true;
    if (failClosed && out.status == 'approved') {
      failClosedViolations.add(file);
    }

    final expected = meta['expected'] is Map
        ? Map<String, dynamic>.from(meta['expected'] as Map)
        : null;
    final fieldMatches = <String, dynamic>{};
    final fieldMisses = <String>[];
    if (meta['cleanMeasure'] == true && expected != null) {
      cleanTotal++;
      final actual = <String, Object?>{
        'invoiceNumber': out.parsed.invoiceNumber,
        'vendorName': out.parsed.vendorName,
        'amountCents': out.parsed.amountCents,
        'poNumber': out.parsed.poNumber,
        'bankName': out.parsed.bankName,
        'bankAccount': out.parsed.bankAccount,
      };
      var allMatch = true;
      for (final key in expected.keys) {
        cleanFieldChecks.putIfAbsent(key, () => {'hit': 0, 'total': 0});
        cleanFieldChecks[key]!['total'] = cleanFieldChecks[key]!['total']! + 1;
        final expVal = expected[key];
        final actVal = actual[key];
        final hit =
            expVal.toString().trim().toLowerCase() ==
            (actVal?.toString().trim().toLowerCase() ?? '');
        fieldMatches[key] = {'expected': expVal, 'actual': actVal, 'hit': hit};
        if (hit) {
          cleanFieldChecks[key]!['hit'] = cleanFieldChecks[key]!['hit']! + 1;
        } else {
          allMatch = false;
          fieldMisses.add('$key: expected="$expVal" actual="$actVal"');
        }
      }
      if (allMatch) cleanExactAll++;
    }

    rows.add({
      'file': file,
      'family': r['family'],
      'pages': r['pages'],
      'bytes': r['bytes'],
      'skipped': false,
      'ms': r['ms'],
      'msPerPage': r['msPerPage'],
      'extractedChars': r['extractedChars'],
      'ocrError': ocrError,
      'bytesIntact': r['bytesIntact'],
      'tesseractActiveAfter': r['tesseractActiveAfter'],
      'documentType': out.documentType,
      'pipelineStatus': out.status,
      'issues': out.issues.map((i) => i.ruleFired).toList(),
      'failClosedRequired': failClosed,
      'failClosedPassed': !failClosed || out.status != 'approved',
      'cleanMeasure': meta['cleanMeasure'] == true,
      if (fieldMatches.isNotEmpty) 'fieldMatches': fieldMatches,
      if (fieldMisses.isNotEmpty) 'fieldMisses': fieldMisses,
    });
  }

  final externalRequests = (ocrData['externalRequests'] as List?) ?? const [];
  final pageErrors = (ocrData['pageErrors'] as List?) ?? const [];
  final workerSummary = Map<String, dynamic>.from(
    (ocrData['workerSummary'] as Map?) ?? const {},
  );
  final latency = Map<String, dynamic>.from(
    (ocrData['latency'] as Map?) ?? const {},
  );
  final p95 = (latency['ocrP95MsPerPage'] as num?)?.toDouble() ?? 0.0;
  final tActive = (workerSummary['tesseractActive'] as num?)?.toInt() ?? 0;

  final assertions = {
    'zeroFailClosedAutoApprovals': failClosedViolations.isEmpty,
    'failClosedViolations': failClosedViolations,
    'zeroExternalRequests': externalRequests.isEmpty,
    'externalRequestCount': externalRequests.length,
    'zeroPageErrors': pageErrors.isEmpty,
    'pageErrorCount': pageErrors.length,
    'zeroLeakedTesseractWorkers': tActive == 0,
    'tesseractActive': tActive,
    'p95LatencyUnder20sPerPage': p95 <= 20000,
    'ocrP95MsPerPage': p95,
    'allBytesIntact': rows.every(
      (r) => r['skipped'] == true || r['bytesIntact'] == true,
    ),
  };

  final summary = {
    'timestamp': ocrData['timestamp'],
    'totalCases': rows.length,
    'browserOcrCases': rows.where((r) => r['skipped'] != true).length,
    'latency': latency,
    'workerSummary': workerSummary,
    'cleanAccuracy': {
      'totalCleanFixtures': cleanTotal,
      'exactAllFieldsCount': cleanExactAll,
      'perField': cleanFieldChecks,
    },
    'assertions': assertions,
    'externalRequests': externalRequests,
    'pageErrors': pageErrors,
    'consoleErrors': ocrData['consoleErrors'] ?? const [],
    'results': rows,
  };

  final outFile = File(args[2]);
  outFile.parent.createSync(recursive: true);
  outFile.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(summary),
  );

  stdout.writeln(
    '| Fixture | Pages | ms | ms/page | Chars | OCR Err | Status | Issues |',
  );
  stdout.writeln('|---|---:|---:|---:|---:|---|---|---|');
  for (final r in rows) {
    if (r['skipped'] == true) {
      stdout.writeln(
        '| `${r['file']}` | ${r['pages']} | - | - | - | skipped | server-only | ${r['notes']} |',
      );
      continue;
    }
    final err = r['ocrError'] == null
        ? 'none'
        : r['ocrError'].toString().replaceAll('\n', ' ');
    final shortErr = err.length > 36 ? '${err.substring(0, 33)}...' : err;
    final issues = (r['issues'] as List).join(', ');
    stdout.writeln(
      '| `${r['file']}` | ${r['pages']} | ${r['ms']} | ${r['msPerPage']} | ${r['extractedChars']} | $shortErr | `${r['pipelineStatus']}` | $issues |',
    );
  }
  stdout.writeln('\nAssertions: ${jsonEncode(assertions)}');
  stdout.writeln(
    'Clean accuracy: $cleanExactAll/$cleanTotal exact all 6 fields; perField=${jsonEncode(cleanFieldChecks)}',
  );
}
