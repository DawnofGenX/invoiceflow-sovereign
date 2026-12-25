/// Pure deterministic engine types for InvoiceFlow Sovereign.
/// No network, no external AI calls, and no dependencies live here. Local
/// pure-Dart semantic inference is invoked separately by the pipeline.
library;

import 'layout_types.dart';

export 'layout_types.dart';

class LineItem {
  final String description;
  final double quantity;
  final int unitPriceCents;
  final int totalCents;

  const LineItem({
    required this.description,
    required this.quantity,
    required this.unitPriceCents,
    required this.totalCents,
  });

  Map<String, dynamic> toJson() => {
        'description': description,
        'quantity': quantity,
        'unit_price_cents': unitPriceCents,
        'total_cents': totalCents,
      };
}

class Issue {
  final String check;
  final String severity; // block | high | medium | low | info
  final String reason;
  final String? ruleFired;

  const Issue({
    required this.check,
    required this.severity,
    required this.reason,
    this.ruleFired,
  });

  bool get isBlocking => severity == 'block' || severity == 'high';

  Map<String, dynamic> toJson() => {
        'check': check,
        'severity': severity,
        'reason': reason,
        'rule_fired': ruleFired,
      };
}

class RuleTrace {
  final String action;
  final String reasoning;
  final double confidence;
  final String? ruleFired;
  final String inputSnapshot;
  final String outputSnapshot;
  final int durationMs;

  const RuleTrace({
    required this.action,
    required this.reasoning,
    required this.confidence,
    required this.ruleFired,
    required this.inputSnapshot,
    required this.outputSnapshot,
    this.durationMs = 0,
  });

  Map<String, dynamic> toJson() => {
        'action': action,
        'reasoning': reasoning,
        'confidence': confidence,
        'rule_fired': ruleFired,
        'input_snapshot': inputSnapshot,
        'output_snapshot': outputSnapshot,
        'duration_ms': durationMs,
      };
}

class VendorContext {
  final String name;
  final String? bankName;
  final String? bankAccountLast4;
  final String? bankFingerprint;
  final String bankBaselineStatus; // locked | unverified_legacy
  final bool isEstablished;
  final String? bankVerifiedAt;

  const VendorContext({
    required this.name,
    this.bankName,
    this.bankAccountLast4,
    this.bankFingerprint,
    this.bankBaselineStatus = 'unverified_legacy',
    this.isEstablished = false,
    this.bankVerifiedAt,
  });
}

class ExistingInvoice {
  final String invoiceNumber;
  final String vendorName;
  final int amountCents;
  final String status;

  const ExistingInvoice({
    required this.invoiceNumber,
    required this.vendorName,
    required this.amountCents,
    this.status = 'approved',
  });
}

class PurchaseOrderInfo {
  final String poNumber;
  final String? vendorName;
  final List<LineItem> items;
  final int totalCents;

  const PurchaseOrderInfo({
    required this.poNumber,
    this.vendorName,
    this.items = const [],
    this.totalCents = 0,
  });
}

class ApprovalRuleInfo {
  final String name;
  final String ruleToken;
  final int minAmountCents;
  final int? maxAmountCents;
  final String approverRole;
  final int priority;

  const ApprovalRuleInfo({
    required this.name,
    required this.ruleToken,
    required this.minAmountCents,
    this.maxAmountCents,
    required this.approverRole,
    this.priority = 0,
  });
}

class EngineInput {
  final String fileName;
  final String? rawText;
  final Map<String, dynamic>? structured;
  final LayoutDocument? layout;
  final VendorContext? vendor;
  final List<ExistingInvoice> existingInvoices;
  final List<PurchaseOrderInfo> purchaseOrders;
  final List<ApprovalRuleInfo> approvalRules;
  final List<String> hiddenSignals;

  const EngineInput({
    this.fileName = 'invoice.txt',
    this.rawText,
    this.structured,
    this.layout,
    this.vendor,
    this.existingInvoices = const [],
    this.purchaseOrders = const [],
    this.approvalRules = const [],
    this.hiddenSignals = const [],
  });
}

class ParsedInvoice {
  String documentType;
  bool scannedOrUnsupported;
  String? unsupportedReason;
  String? invoiceNumber;
  String? vendorName;
  String? vendorEmail;
  int amountCents;
  String currency;
  int? taxAmountCents;
  DateTime? invoiceDate;
  DateTime? dueDate;
  String? poNumber;
  String? bankName;
  String? bankAccount;
  List<LineItem> lineItems;
  String rawText;
  String? extractionReasoning;
  Map<String, List<int>> fieldProvenance;

  ParsedInvoice({
    this.documentType = 'invoice',
    this.scannedOrUnsupported = false,
    this.unsupportedReason,
    this.invoiceNumber,
    this.vendorName,
    this.vendorEmail,
    this.amountCents = 0,
    this.currency = 'USD',
    this.taxAmountCents,
    this.invoiceDate,
    this.dueDate,
    this.poNumber,
    this.bankName,
    this.bankAccount,
    List<LineItem>? lineItems,
    this.rawText = '',
    this.extractionReasoning,
    Map<String, List<int>>? fieldProvenance,
  }) : lineItems = lineItems ?? <LineItem>[],
       fieldProvenance = fieldProvenance ?? <String, List<int>>{};
}

class EngineOutput {
  final String documentType;
  final String status;
  final ParsedInvoice parsed;
  final List<Issue> issues;
  final List<RuleTrace> traces;
  final String brief;
  final String? approvalRuleToken;
  final String? requiredRole;
  final bool isNewVendor;
  final String? bankFingerprintInput;
  final String? computedBankFingerprint;
  final double confidence;

  const EngineOutput({
    required this.documentType,
    required this.status,
    required this.parsed,
    required this.issues,
    required this.traces,
    required this.brief,
    this.approvalRuleToken,
    this.requiredRole,
    this.isNewVendor = false,
    this.bankFingerprintInput,
    this.computedBankFingerprint,
    this.confidence = 1.0,
  });

  bool get hasBlockingIssue => issues.any((i) => i.isBlocking);
}

/// Fixed-point money parsing: converts dollar-decimal strings/numbers to cents
/// without floating-point arithmetic.
int? parseMoneyToCents(dynamic value) {
  if (value == null) return null;
  if (value is int) return value * 100;
  if (value is double) {
    if (!value.isFinite) return null;
    return (value * 100).round();
  }
  final s = value.toString().trim().replaceAll(',', '').replaceAll('\$', '');
  if (s.isEmpty) return null;
  final m = RegExp(r'^(-)?(\d+)(?:\.(\d+))?$').firstMatch(s);
  if (m == null) return null;
  final sign = m.group(1) == '-' ? -1 : 1;
  final whole = int.parse(m.group(2)!);
  final fracRaw = m.group(3) ?? '';
  var frac = fracRaw.padRight(2, '0').substring(0, 2);
  var cents = whole * 100 + int.parse(frac);
  if (fracRaw.length > 2 && int.parse(fracRaw[2]) >= 5) cents += 1;
  return sign * cents;
}

/// Parse a value that is already expressed in cents.
int? parseCents(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) {
    if (!value.isFinite) return null;
    return value.round();
  }
  final s = value.toString().trim();
  return int.tryParse(s);
}

String formatCents(int cents, {String symbol = '\$'}) {
  final neg = cents < 0;
  final abs = cents.abs();
  final whole = abs ~/ 100;
  final frac = (abs % 100).toString().padLeft(2, '0');
  return '${neg ? '-' : ''}$symbol$whole.$frac';
}

String normAlnum(String s) =>
    s.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

double round3(double v) => (v * 1000).round() / 1000.0;

String canonicalizeForSnapshot(Object? value) {
  // Simple stable-ish snapshot serializer; full canonical JSON lives in security.
  return value == null ? 'null' : value.toString();
}
