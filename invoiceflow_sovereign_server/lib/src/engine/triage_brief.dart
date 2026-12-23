import 'engine_types.dart';

/// Deterministic, rule-templated remediation brief. No generative LLM.
String buildTriageBrief({
  required String status,
  required List<Issue> issues,
  String? approvalRuleToken,
  String? requiredRole,
}) {
  if (status == 'needs_review') {
    final lines = <String>[
      'HOLD — manual review required. Do not pay until every blocking control below is resolved.',
    ];
    for (final issue in issues.where((i) => i.isBlocking)) {
      final token = issue.ruleFired ?? issue.check;
      final action = _actionFor(token);
      lines.add('• [$token] ${issue.reason} → $action');
    }
    if (issues.every((i) => !i.isBlocking)) {
      lines.add('• Review flagged exception(s) before approval.');
    }
    return lines.join('\n');
  }
  if (status == 'awaiting_approval') {
    final token = approvalRuleToken ?? 'manual_approval';
    if (token == 'new_vendor_verification') {
      return 'AWAITING MANAGER VERIFICATION — new vendor. Verify vendor legitimacy, tax details, and bank baseline before approving. No payment executes in this demo (mock payment scheduled only).';
    }
    return 'AWAITING $requiredRole APPROVAL — amount threshold rule $token. Approver must sign before mock payment scheduling.';
  }
  if (status == 'rejected') {
    return 'REJECTED — document is not a valid invoice. No further processing.';
  }
  if (status == 'approved') {
    return 'AUTO-APPROVED — all deterministic controls passed. Payment execution is out of scope; status moves to mock payment scheduled only.';
  }
  return 'Deterministic triage complete.';
}

String _actionFor(String token) {
  switch (token) {
    case 'bank_detail_drift':
      return 'Contact the vendor using a previously verified phone number (never the contact details on this invoice) and confirm the changed bank account before releasing payment.';
    case 'bank_baseline_verification_required':
      return 'Manager must verify the bank details once; after verification, lock the vendor bank fingerprint baseline.';
    case 'prompt_injection_check':
      return 'Quarantine document; inspect hidden/override content. A manager may waive only with a recorded reason if the text is a legitimate footnote.';
    case 'semantic_injection_check':
      return 'Review the quoted paraphrase and local-model score. A manager may waive only with a recorded reason if the flagged language is legitimate invoice wording.';
    case 'duplicate_detected':
      return 'Investigate potential duplicate; reject or merge with the existing invoice before any payment.';
    case 'po_mismatch':
      return 'Obtain corrected PO number or a valid purchase order from procurement.';
    case 'line_item_mismatch':
      return 'Reconcile quantities/prices with the PO line items; request a corrected invoice.';
    case 'invoice_identity_missing':
      return 'Obtain a complete invoice with invoice number and positive amount.';
    case 'line_sum_mismatch':
    case 'tax_not_applied_to_total':
      return 'Ask the vendor to correct the total/tax arithmetic and resubmit.';
    case 'amount_3x_average':
      return 'Verify the unusual amount against purchase justification and vendor history before approval.';
    default:
      return 'Resolve the flagged control and resubmit or escalate to the finance manager.';
  }
}
