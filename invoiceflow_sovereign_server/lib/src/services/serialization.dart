import 'dart:convert';

import '../generated/protocol.dart';

String roleToken(AppRole role) => switch (role) {
  AppRole.apOperator => 'operator',
  AppRole.financeManager => 'manager',
  AppRole.auditor => 'auditor',
};

AppRole roleFromToken(String token) => switch (token.trim().toLowerCase()) {
  'operator' => AppRole.apOperator,
  'manager' || 'finance_manager' || 'financemanager' => AppRole.financeManager,
  'auditor' => AppRole.auditor,
  _ => throw ApiException(
    code: 'INVALID_ROLE',
    message: 'Unknown role token: $token',
  ),
};

String statusToken(InvoiceStatus s) => switch (s) {
  InvoiceStatus.pending => 'pending',
  InvoiceStatus.extracting => 'extracting',
  InvoiceStatus.validating => 'validating',
  InvoiceStatus.needs_review => 'needs_review',
  InvoiceStatus.awaiting_approval => 'awaiting_approval',
  InvoiceStatus.approved => 'approved',
  InvoiceStatus.payment_scheduled => 'payment_scheduled',
  InvoiceStatus.paid => 'paid',
  InvoiceStatus.rejected => 'rejected',
  InvoiceStatus.error => 'error',
};

String baselineToken(BankBaselineStatus s) => switch (s) {
  BankBaselineStatus.locked => 'locked',
  BankBaselineStatus.unverified_legacy => 'unverified_legacy',
};

String approvalStatusToken(ApprovalStatus s) => switch (s) {
  ApprovalStatus.pending => 'pending',
  ApprovalStatus.approved => 'approved',
  ApprovalStatus.rejected => 'rejected',
};

String iso(DateTime? d) => d?.toUtc().toIso8601String() ?? '';

Map<String, dynamic> userMap(AppUser u) => {
  'id': u.id,
  'email': u.email,
  'display_name': u.displayName,
  'role': roleToken(u.role),
};

Map<String, dynamic> vendorMap(Vendor v) => {
  'id': v.id,
  'name': v.name,
  'normalized_name': v.normalizedName,
  'bank_name': v.bankName,
  'bank_account_last4': v.bankAccountLast4,
  'bank_fingerprint': v.bankFingerprint,
  'bank_baseline_status': baselineToken(v.bankBaselineStatus),
  'bank_verified_at': iso(v.bankVerifiedAt),
  'is_established': v.isEstablished,
  'created_at': iso(v.createdAt),
};

Map<String, dynamic> invoiceMap(Invoice i) {
  List<dynamic> parseJsonList(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      return decoded is List ? decoded : const [];
    } catch (_) {
      return const [];
    }
  }

  Map<String, dynamic> parseJsonMap(String? raw) {
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : const {};
    } catch (_) {
      return const {};
    }
  }

  return {
    'id': i.id,
    'invoice_number': i.invoiceNumber,
    'vendor_name': i.vendorName,
    'vendor_email': i.vendorEmail,
    'amount_cents': i.amountCents,
    'currency': i.currency,
    'tax_amount_cents': i.taxAmountCents,
    'invoice_date': iso(i.invoiceDate),
    'due_date': iso(i.dueDate),
    'po_number': i.poNumber,
    'bank_name': i.bankName,
    'bank_account_last4': i.bankAccountLast4,
    'bank_fingerprint': i.bankFingerprint,
    'line_items': parseJsonList(i.lineItemsJson),
    'source_file_name': i.sourceFileName,
    'document_type': i.documentType,
    'status': statusToken(i.status),
    'raw_text': i.rawText ?? '',
    'extracted_fields': parseJsonMap(i.extractedFieldsJson),
    'issues': parseJsonList(i.issuesJson),
    'brief': i.brief ?? '',
    'created_at': iso(i.createdAt),
    'updated_at': iso(i.updatedAt),
  };
}

Map<String, dynamic> auditEntryMap(AuditEntry e) => {
  'id': e.id,
  'seq': e.seq,
  'invoice_id': e.invoiceId,
  'actor': e.actor,
  'actor_role': e.actorRole,
  'action': e.action,
  'reasoning': e.reasoning,
  'confidence': e.confidence,
  'rule_fired': e.ruleFired,
  'input_snapshot': e.inputSnapshot,
  'output_snapshot': e.outputSnapshot,
  'duration_ms': e.durationMs,
  'prev_hash': e.prevHash,
  'entry_hash': e.entryHash,
  'signature_json': e.signatureJson,
  'created_at': iso(e.createdAt),
};

Map<String, dynamic> approvalRequestMap(ApprovalRequest r) => {
  'id': r.id,
  'invoice_id': r.invoiceId,
  'rule_token': r.ruleToken,
  'required_role': r.requiredRole,
  'status': approvalStatusToken(r.status),
  'decided_by': r.decidedBy,
  'reason': r.reason,
  'created_at': iso(r.createdAt),
  'decided_at': iso(r.decidedAt),
};
