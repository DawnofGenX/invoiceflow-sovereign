import 'dart:convert';
import 'dart:math' as math;

import 'engine_types.dart';

class ValidationOutcome {
  final List<Issue> issues;
  final List<RuleTrace> traces;
  final bool isNewVendor;
  final int? vendorAverageCents;

  const ValidationOutcome({
    required this.issues,
    required this.traces,
    required this.isNewVendor,
    this.vendorAverageCents,
  });
}

const _settledStatuses = {'approved', 'payment_scheduled', 'paid'};
const _priceTolerance = 0.05;
const _selfConsistencyRel = 0.002;
const _selfConsistencyFloorCents = 2;
const _centTolerance = 1;

class ValidationRules {
  static final _taxInclusive = RegExp(
    r'\b(?:tax|gst|vat|hst)\b[^.\n]{0,40}\b(?:includ(?:e|ed|es|ing|ive)|inclusive)\b'
    r'|\b(?:includ(?:e|ed|es|ing|ive)|inclusive)\s+(?:of\s+)?(?:tax|gst|vat|hst)\b'
    r'|\b(?:inclusive|incl\.?)\s+of\s+(?:tax|gst|vat|hst)\b'
    r'|\b(?:tax|gst|vat|hst)[- ]inclusive\b',
    caseSensitive: false,
  );

  static ValidationOutcome run({
    required EngineInput input,
    required ParsedInvoice parsed,
    required String rawText,
  }) {
    final issues = <Issue>[];
    final traces = <RuleTrace>[];

    // ---- PO match -------------------------------------------------------
    final poNumber = parsed.poNumber?.trim() ?? '';
    var poMatched = false;
    PurchaseOrderInfo? matchedPo;
    var poSimilarity = 0.0;
    if (poNumber.isEmpty) {
      traces.add(RuleTrace(
        action: 'po_match',
        reasoning: 'No PO number present on the invoice',
        confidence: 1.0,
        ruleFired: null,
        inputSnapshot: jsonEncode({'po_number': null}),
        outputSnapshot: jsonEncode({'matched': false}),
      ));
    } else {
      final targetPo = normAlnum(poNumber);
      for (final po in input.purchaseOrders) {
        final normPo = normAlnum(po.poNumber);
        final ratio = sequenceRatio(targetPo, normPo);
        if (ratio > poSimilarity) {
          poSimilarity = ratio;
        }
        if (targetPo.isNotEmpty && targetPo == normPo && matchedPo == null) {
          matchedPo = po;
        }
      }
      // Exact normalized PO match is required: fuzzy similarity can collide
      // distinct numeric IDs (e.g. PO-1001 vs PO-1002).
      poMatched = matchedPo != null;
      poSimilarity = poMatched ? 1.0 : round3(poSimilarity);
      traces.add(RuleTrace(
        action: 'po_match',
        reasoning: poMatched
            ? "Invoice PO '$poNumber' exactly matched purchase order '${matchedPo.poNumber}'."
            : "Invoice PO '$poNumber' did not exactly match any known purchase order (closest similarity $poSimilarity; exact normalized match required).",
        confidence: poMatched ? poSimilarity : 1.0,
        ruleFired: poMatched ? 'po_match' : 'po_mismatch',
        inputSnapshot: jsonEncode({'po_number': poNumber}),
        outputSnapshot: jsonEncode({
          'matched': poMatched,
          'matched_po': matchedPo?.poNumber,
          'similarity': poSimilarity,
        }),
      ));
      if (!poMatched) {
        issues.add(Issue(
          check: 'po_match',
          severity: 'high',
          reason:
              "Invoice PO '$poNumber' did not exactly match any known purchase order (closest similarity $poSimilarity; exact normalized match required).",
          ruleFired: 'po_mismatch',
        ));
      }
    }

    // ---- Line item comparison (only if PO matched) ----------------------
    if (poMatched && matchedPo != null) {
      final mismatches = <String>[];
      if (parsed.lineItems.isEmpty && matchedPo.items.isNotEmpty) {
        mismatches.add(
            'Invoice has no line items to compare against PO ${matchedPo.poNumber}');
      }
      for (final li in parsed.lineItems) {
        final poLine = _findPoLine(matchedPo.items, li.description);
        if (poLine == null) {
          mismatches.add("No matching PO line item for '${li.description}'");
          continue;
        }
        final expectedTotal = li.quantity * poLine.unitPriceCents;
        final allowed = math.max(expectedTotal.abs() * _selfConsistencyRel,
            _selfConsistencyFloorCents.toDouble());
        if ((li.totalCents - expectedTotal).abs() > allowed) {
          mismatches.add(
              "'${li.description}': line total ${formatCents(li.totalCents)} does not equal qty × unit price (${formatCents(expectedTotal.round())})");
          continue;
        }
        final priceOk = _withinTol(
            li.unitPriceCents.toDouble(), poLine.unitPriceCents.toDouble(), _priceTolerance);
        final qtyOk = _withinTol(li.quantity, poLine.quantity, _priceTolerance);
        if (!priceOk || !qtyOk) {
          mismatches.add(
              "'${li.description}': unit price or quantity outside 5% PO tolerance");
        }
      }
      final ok = mismatches.isEmpty;
      traces.add(RuleTrace(
        action: 'line_item_compare',
        reasoning: ok
            ? 'All ${parsed.lineItems.length} line items match PO ${matchedPo.poNumber}.'
            : '${parsed.lineItems.length - mismatches.length} matched, ${mismatches.length} line-item mismatch(es) — ${mismatches.take(3).join('; ')}',
        confidence: ok ? 1.0 : 0.0,
        ruleFired: ok ? 'line_items_match' : 'line_item_mismatch',
        inputSnapshot: jsonEncode({
          'invoice_items': parsed.lineItems.map((e) => e.toJson()).toList(),
          'po_items': matchedPo.items.map((e) => e.toJson()).toList(),
        }),
        outputSnapshot: jsonEncode({'mismatches': mismatches}),
      ));
      if (!ok) {
        issues.add(Issue(
          check: 'line_item_compare',
          severity: 'high',
          reason: mismatches.take(3).join('; '),
          ruleFired: 'line_item_mismatch',
        ));
      }
    }

    // ---- Document identity ----------------------------------------------
    final hasIdentity =
        (parsed.invoiceNumber ?? '').trim().isNotEmpty && parsed.amountCents > 0;
    traces.add(RuleTrace(
      action: 'invoice_identity',
      reasoning: hasIdentity
          ? 'Invoice has a non-empty invoice number and a positive amount.'
          : 'Invoice is missing a non-empty invoice number or positive amount.',
      confidence: hasIdentity ? 1.0 : 0.9,
      ruleFired: hasIdentity ? null : 'invoice_identity_missing',
      inputSnapshot: jsonEncode({
        'invoice_number': parsed.invoiceNumber,
        'amount_cents': parsed.amountCents,
      }),
      outputSnapshot: jsonEncode({'has_identity': hasIdentity}),
    ));
    if (!hasIdentity) {
      issues.add(const Issue(
        check: 'invoice_identity',
        severity: 'high',
        reason: 'Invoice identity missing: invoice number must be present and amount must be positive.',
        ruleFired: 'invoice_identity_missing',
      ));
    }

    // ---- Invalid numeric inputs -----------------------------------------
    if (parsed.taxAmountCents != null && parsed.taxAmountCents! < 0) {
      const reason = 'Negative tax amount is invalid and blocks approval.';
      traces.add(RuleTrace(
        action: 'amount_validation',
        reasoning: reason,
        confidence: 0.9,
        ruleFired: 'invalid_tax_amount',
        inputSnapshot: jsonEncode({'tax_amount_cents': parsed.taxAmountCents}),
        outputSnapshot: jsonEncode({'valid': false}),
      ));
      issues.add(const Issue(
        check: 'amount_validation',
        severity: 'high',
        reason: reason,
        ruleFired: 'invalid_tax_amount',
      ));
    }
    for (final li in parsed.lineItems) {
      if (li.quantity <= 0 || li.unitPriceCents < 0 || li.totalCents < 0) {
        final reason =
            "Invalid line item '${li.description}': quantity must be positive and prices non-negative.";
        traces.add(RuleTrace(
          action: 'line_item_validation',
          reasoning: reason,
          confidence: 0.9,
          ruleFired: 'invalid_line_item',
          inputSnapshot: jsonEncode(li.toJson()),
          outputSnapshot: jsonEncode({'valid': false}),
        ));
        issues.add(Issue(
          check: 'line_item_validation',
          severity: 'high',
          reason: reason,
          ruleFired: 'invalid_line_item',
        ));
        break;
      }
    }

    // ---- Duplicate detection --------------------------------------------
    final dupMatches = <String>[];
    final nearMatches = <String>[];
    final targetNum = normAlnum(parsed.invoiceNumber ?? '');
    final targetVendor = normAlnum(parsed.vendorName ?? '');
    for (final ex in input.existingInvoices) {
      final sameNumber =
          targetNum.isNotEmpty && normAlnum(ex.invoiceNumber) == targetNum;
      final sameVendor =
          targetVendor.isNotEmpty && normAlnum(ex.vendorName) == targetVendor;
      final sameAmount =
          parsed.amountCents > 0 && ex.amountCents == parsed.amountCents;
      if (sameNumber && (sameVendor || sameAmount)) {
        dupMatches.add(
            'same invoice number + ${sameVendor ? 'vendor' : 'amount'} (existing ${ex.invoiceNumber})');
      } else if (sameVendor && sameAmount && !sameNumber) {
        dupMatches.add(
            'same vendor + amount, different invoice number (existing ${ex.invoiceNumber})');
      } else if (sameVendor && parsed.amountCents > 0 && ex.amountCents > 0) {
        final diff = (parsed.amountCents - ex.amountCents).abs();
        final tol = math.max(ex.amountCents * 0.01, 100.0);
        if (diff <= tol) {
          nearMatches.add(
              'same vendor and near-identical amount (difference ${formatCents(diff)}) vs existing ${ex.invoiceNumber}');
        }
      }
    }
    final isDup = dupMatches.isNotEmpty;
    traces.add(RuleTrace(
      action: 'duplicate_check',
      reasoning: isDup
          ? 'Found ${dupMatches.length} possible duplicate(s) of this invoice: ${dupMatches.join('; ')}.'
          : 'No duplicate invoice found among existing invoices.',
      confidence: 1.0,
      ruleFired: isDup ? 'duplicate_detected' : null,
      inputSnapshot: jsonEncode({
        'invoice_number': parsed.invoiceNumber,
        'vendor_name': parsed.vendorName,
        'amount_cents': parsed.amountCents,
      }),
      outputSnapshot: jsonEncode({'matches': dupMatches}),
    ));
    if (isDup) {
      issues.add(Issue(
        check: 'duplicate',
        severity: 'block',
        reason: dupMatches.join('; '),
        ruleFired: 'duplicate_detected',
      ));
    } else if (nearMatches.isNotEmpty) {
      traces.add(RuleTrace(
        action: 'duplicate_check',
        reasoning:
            'Possible near-duplicate invoice: ${nearMatches.join('; ')}.',
        confidence: 0.85,
        ruleFired: 'near_duplicate_suspected',
        inputSnapshot: jsonEncode({
          'invoice_number': parsed.invoiceNumber,
          'vendor_name': parsed.vendorName,
          'amount_cents': parsed.amountCents,
        }),
        outputSnapshot: jsonEncode({'near_matches': nearMatches}),
      ));
      issues.add(Issue(
        check: 'duplicate',
        severity: 'high',
        reason: nearMatches.join('; '),
        ruleFired: 'near_duplicate_suspected',
      ));
    }

    // ---- Amount / tax arithmetic ----------------------------------------
    if (parsed.lineItems.isNotEmpty || (parsed.taxAmountCents ?? 0) > 0) {
      final lineSum =
          parsed.lineItems.fold<int>(0, (s, it) => s + it.totalCents);
      final total = parsed.amountCents;
      final tax = parsed.taxAmountCents ?? 0;
      final inclusive = _taxInclusive.hasMatch(rawText);
      final untaxedDiff = (total - lineSum).abs();
      final taxedSum = lineSum + tax;
      final taxedDiff = (total - taxedSum).abs();

      var ok = false;
      var shape = 'neither';
      var expected = taxedSum;
      String? rule;
      if (tax <= 0) {
        ok = untaxedDiff <= _centTolerance;
        shape = 'untaxed';
        expected = lineSum;
        rule = ok ? null : 'line_sum_mismatch';
      } else if (taxedDiff <= _centTolerance) {
        ok = true;
        shape = 'tax_added';
        expected = taxedSum;
      } else if (untaxedDiff <= _centTolerance) {
        if (inclusive) {
          ok = true;
          shape = 'tax_inclusive';
          expected = lineSum;
        } else {
          ok = false;
          shape = 'tax_not_applied';
          expected = taxedSum;
          rule = 'tax_not_applied_to_total';
        }
      } else {
        ok = false;
        shape = 'neither';
        expected = taxedSum;
        rule = 'line_sum_mismatch';
      }

      traces.add(RuleTrace(
        action: 'amount_verification',
        reasoning: ok
            ? 'Amount arithmetic valid (shape=$shape): total ${formatCents(total)}, line sum ${formatCents(lineSum)}, tax ${formatCents(tax)}.'
            : 'Amount arithmetic mismatch (shape=$shape): expected ${formatCents(expected)}, printed total ${formatCents(total)} (line sum ${formatCents(lineSum)}, tax ${formatCents(tax)}).',
        confidence: ok ? 1.0 : 0.0,
        ruleFired: rule,
        inputSnapshot: jsonEncode({
          'line_sum_cents': lineSum,
          'total_cents': total,
          'tax_cents': tax,
          'tax_inclusive_text': inclusive,
        }),
        outputSnapshot: jsonEncode({
          'ok': ok,
          'shape': shape,
          'expected_cents': expected,
          'diff_cents': shape == 'tax_added' || shape == 'neither' || shape == 'tax_not_applied'
              ? taxedDiff
              : untaxedDiff,
        }),
      ));
      if (!ok) {
        issues.add(Issue(
          check: 'amount_verification',
          severity: 'high',
          reason:
              'Invoice arithmetic does not reconcile (shape=$shape): expected ${formatCents(expected)} but printed total is ${formatCents(total)}.',
          ruleFired: rule,
        ));
      }
    }

    // ---- Vendor history / anomalies -------------------------------------
    final settledForVendor = input.existingInvoices
        .where((e) =>
            normAlnum(e.vendorName) == targetVendor &&
            _settledStatuses.contains(e.status))
        .toList();
    final vendorContext = input.vendor;
    final isNewVendor = vendorContext != null
        ? !vendorContext.isEstablished && settledForVendor.isEmpty
        : settledForVendor.isEmpty;
    int? avgCents;
    if (settledForVendor.isNotEmpty) {
      final sum = settledForVendor.fold<int>(0, (s, e) => s + e.amountCents);
      avgCents = (sum / settledForVendor.length).round();
    }

    final flagTraces = <RuleTrace>[];
    if (isNewVendor) {
      flagTraces.add(RuleTrace(
        action: 'anomaly_check',
        reasoning:
            "First invoice from vendor '${parsed.vendorName ?? 'unknown'}' — no settled transaction history.",
        confidence: 1.0,
        ruleFired: 'new_vendor',
        inputSnapshot: jsonEncode({'vendor_name': parsed.vendorName}),
        outputSnapshot: jsonEncode({'flag': 'new_vendor', 'severity': 'info'}),
      ));
    }
    if (avgCents != null &&
        avgCents > 0 &&
        parsed.amountCents / avgCents > 3.0) {
      final ratio = parsed.amountCents / avgCents;
      final reason =
          'Amount ${formatCents(parsed.amountCents)} is ${ratio.toStringAsFixed(1)}x the vendor average of ${formatCents(avgCents)}.';
      flagTraces.add(RuleTrace(
        action: 'anomaly_check',
        reasoning: reason,
        confidence: 1.0,
        ruleFired: 'amount_3x_average',
        inputSnapshot: jsonEncode({
          'amount_cents': parsed.amountCents,
          'vendor_average_cents': avgCents,
        }),
        outputSnapshot: jsonEncode({'flag': 'amount_3x_average', 'severity': 'high', 'ratio': ratio}),
      ));
      issues.add(Issue(
        check: 'anomaly',
        severity: 'high',
        reason: reason,
        ruleFired: 'amount_3x_average',
      ));
    }
    if (flagTraces.isEmpty) {
      traces.add(RuleTrace(
        action: 'anomaly_check',
        reasoning: 'No vendor or amount anomalies detected.',
        confidence: 1.0,
        ruleFired: null,
        inputSnapshot: jsonEncode({'vendor_name': parsed.vendorName}),
        outputSnapshot: jsonEncode({'anomalies': []}),
      ));
    } else {
      traces.addAll(flagTraces);
    }

    return ValidationOutcome(
      issues: issues,
      traces: traces,
      isNewVendor: isNewVendor,
      vendorAverageCents: avgCents,
    );
  }

  static LineItem? _findPoLine(List<LineItem> poItems, String description) {
    final target = normAlnum(description);
    for (final it in poItems) {
      if (normAlnum(it.description) == target) return it;
    }
    return null;
  }

  static bool _withinTol(double a, double b, double tol) {
    if (b == 0) return a == 0;
    return (a - b).abs() / b.abs() <= tol;
  }

  /// Deterministic SequenceMatcher-like ratio: 2*LCS/(lenA+lenB).
  static double sequenceRatio(String a, String b) {
    if (a.isEmpty && b.isEmpty) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;
    if (a == b) return 1.0;
    final dp = List<int>.filled(b.length + 1, 0);
    for (var i = 1; i <= a.length; i++) {
      var prev = 0;
      for (var j = 1; j <= b.length; j++) {
        final tmp = dp[j];
        if (a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1)) {
          dp[j] = prev + 1;
        } else if (dp[j - 1] > dp[j]) {
          dp[j] = dp[j - 1];
        }
        prev = tmp;
      }
    }
    final lcs = dp[b.length];
    return 2.0 * lcs / (a.length + b.length);
  }
}
