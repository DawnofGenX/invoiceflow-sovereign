import 'dart:convert';

import '../ai/semantic_guard.dart';
import 'approval.dart';
import 'bank_drift.dart';
import 'engine_types.dart';
import 'parser.dart';
import 'prompt_injection.dart';
import 'triage_brief.dart';
import 'validation_rules.dart';

/// Deterministic orchestration pipeline with a local assistive semantic screen.
/// Order: parse → deterministic prompt-injection screening → local distilled
/// semantic screen (pure CPU) → validation controls → bank-detail drift →
/// approval routing. Never imports or performs network calls; deterministic
/// rules remain authoritative and the local model only adds a review hold.
EngineOutput runDeterministicPipeline(EngineInput input) {
  final parsed = InvoiceParser.parse(input);
  final traces = <RuleTrace>[];
  final issues = <Issue>[];

  // Fail-closed unsupported / scanned input.
  if (parsed.scannedOrUnsupported) {
    final reason = parsed.unsupportedReason ??
        'Scanned or unsupported document cannot be processed by deterministic-rules-v1.';
    traces.add(RuleTrace(
      action: 'document_classify',
      reasoning: reason,
      confidence: 0.3,
      ruleFired: 'local_engine_unavailable',
      inputSnapshot: jsonEncode({'file_name': input.fileName}),
      outputSnapshot: jsonEncode({'fail_closed': true}),
    ));
    issues.add(Issue(
      check: 'document_classify',
      severity: 'high',
      reason: reason,
      ruleFired: 'local_engine_unavailable',
    ));
    return EngineOutput(
      documentType: 'scanned_image',
      status: 'needs_review',
      parsed: parsed,
      issues: issues,
      traces: traces,
      brief: buildTriageBrief(status: 'needs_review', issues: issues),
      confidence: 0.3,
    );
  }

  // Non-invoice rejection.
  if (parsed.documentType != 'invoice') {
    traces.add(RuleTrace(
      action: 'finalize',
      reasoning: 'Document classified as non-invoice; rejected without downstream processing.',
      confidence: 1.0,
      ruleFired: 'not_an_invoice',
      inputSnapshot: jsonEncode({'document_type': parsed.documentType}),
      outputSnapshot: jsonEncode({'status': 'rejected'}),
    ));
    return EngineOutput(
      documentType: parsed.documentType,
      status: 'rejected',
      parsed: parsed,
      issues: issues,
      traces: traces,
      brief: buildTriageBrief(status: 'rejected', issues: issues),
    );
  }

  final rawText = parsed.rawText;

  // 1) Prompt-injection screening BEFORE downstream reasoning.
  // Screen raw text AND every structured string field (vendor, descriptions,
  // bank details, etc.) so JSON invoices cannot hide override instructions in
  // fields the raw-text-only screen would miss.
  final screenedParts = <String>[rawText];
  _collectStrings(input.structured, screenedParts);
  screenedParts.addAll([
    parsed.vendorName ?? '',
    parsed.vendorEmail ?? '',
    parsed.invoiceNumber ?? '',
    parsed.poNumber ?? '',
    parsed.bankName ?? '',
    parsed.bankAccount ?? '',
    for (final li in parsed.lineItems) li.description,
  ]);
  final screeningText = screenedParts.where((e) => e.isNotEmpty).join('\n');
  final injection = PromptInjectionScreen.screen(
    rawText: screeningText,
    externalHiddenSignals: input.hiddenSignals,
  );
  final injectionDetected = injection.detected;
  traces.add(RuleTrace(
    action: 'prompt_injection_screen',
    reasoning: injectionDetected
        ? 'Policy-bypass or hidden-content instruction signal detected before downstream reasoning: ${injection.summary}.'
        : 'No prompt-injection or hidden-content override signals detected.',
    confidence: injectionDetected ? 0.95 : 1.0,
    ruleFired: injectionDetected ? 'prompt_injection_check' : null,
    inputSnapshot: jsonEncode({
      'raw_text_preview': screeningText.length > 500
          ? screeningText.substring(0, 500)
          : screeningText,
      'file_name': input.fileName,
    }),
    outputSnapshot: jsonEncode({
      'detected': injectionDetected,
      'patterns': injection.patterns,
      'hidden_signals': injection.hiddenSignals,
    }),
  ));
  if (injectionDetected) {
    issues.add(Issue(
      check: 'prompt_injection_screen',
      severity: 'high',
      reason:
          'Hidden or instruction-override content detected (${injection.summary}); auto-approval blocked pending review.',
      ruleFired: 'prompt_injection_check',
    ));
  }

  // 1b) Locally distilled semantic screen. Pure CPU, no external calls; it
  // catches paraphrased policy-bypass language that deterministic patterns
  // miss while leaving the deterministic rules authoritative.
  final semanticSegments = <String>[rawText, ...screenedParts];
  final semantic = SemanticGuardEngine.instance.evaluateSegments(semanticSegments);
  traces.add(RuleTrace(
    action: 'local_ai_semantic_screen',
    reasoning: semantic.flagged
        ? 'Local distilled semantic screen flagged a policy-bypass paraphrase '
            '(p=${semantic.attackProbability.toStringAsFixed(3)}, threshold '
            '${semantic.threshold.toStringAsFixed(2)}; signals: '
            '${semantic.topSignals.join(", ")}); routed to needs_review.'
        : semantic.reviewSuggested
            ? 'Local distilled semantic screen found elevated but sub-threshold '
                'semantic risk (p=${semantic.attackProbability.toStringAsFixed(3)} '
                'below threshold ${semantic.threshold.toStringAsFixed(2)}); '
                'deterministic controls continue.'
            : 'Local distilled semantic screen found no paraphrase-level '
                'policy-bypass signal (p=${semantic.attackProbability.toStringAsFixed(3)}, '
                'threshold ${semantic.threshold.toStringAsFixed(2)}).',
    confidence: semantic.flagged
        ? semantic.attackProbability
        : semantic.benignProbability,
    ruleFired: semantic.flagged ? 'semantic_injection_check' : null,
    inputSnapshot: jsonEncode({
      'model_id': SemanticGuardEngine.modelId,
      'runtime': 'pure-dart-cpu',
      'screened_text_length': screeningText.length,
      'segment_count': semantic.segmentCount,
      'threshold': semantic.threshold,
      'review_threshold': semantic.reviewThreshold,
    }),
    outputSnapshot: jsonEncode(semantic.toJson()),
    durationMs: (semantic.durationUs / 1000).ceil(),
  ));
  if (semantic.flagged) {
    issues.add(Issue(
      check: 'local_ai_semantic_screen',
      severity: 'high',
      reason:
          'Locally distilled semantic screen flagged a paraphrased policy-bypass '
          'instruction (p=${semantic.attackProbability.toStringAsFixed(3)}, '
          'threshold ${semantic.threshold.toStringAsFixed(2)}). '
          'Signals: ${semantic.topSignals.join(", ")}. Auto-approval blocked '
          'pending human review.',
      ruleFired: 'semantic_injection_check',
    ));
  }

  // 2) Validation rules.
  final validation =
      ValidationRules.run(input: input, parsed: parsed, rawText: rawText);
  issues.addAll(validation.issues);
  traces.addAll(validation.traces);

  // 3) Bank-detail drift / legacy baseline.
  final drift = evaluateBankDrift(
    vendor: input.vendor,
    bankName: parsed.bankName,
    bankAccount: parsed.bankAccount,
  );
  traces.add(RuleTrace(
    action: 'bank_detail_check',
    reasoning: drift.reasoning,
    confidence: drift.confidence,
    ruleFired: drift.ruleFired,
    inputSnapshot: jsonEncode({
      'vendor_name': input.vendor?.name ?? parsed.vendorName,
      'bank_name': parsed.bankName,
      'bank_account_last4': bankAccountLast4(parsed.bankAccount),
      'vendor_baseline_status': input.vendor?.bankBaselineStatus,
    }),
    outputSnapshot: jsonEncode({
      'rule_fired': drift.ruleFired,
      'computed_fingerprint': drift.fingerprint,
      'baseline_fingerprint': input.vendor?.bankFingerprint,
    }),
  ));
  if (drift.ruleFired != null && drift.issueReason != null) {
    issues.add(Issue(
      check: 'bank_detail_check',
      severity: 'high',
      reason: drift.issueReason!,
      ruleFired: drift.ruleFired,
    ));
  }

  // 4) Approval routing.
  final blocking = issues.any((i) => i.isBlocking);
  String status;
  String? approvalToken;
  String? requiredRole;
  RuleTrace? routeTrace;

  if (blocking) {
    status = 'needs_review';
  } else {
    final decision = decideApproval(
      amountCents: parsed.amountCents,
      isNewVendor: validation.isNewVendor,
      vendorName: parsed.vendorName ?? input.vendor?.name ?? 'Unknown vendor',
      rules: input.approvalRules,
    );
    approvalToken = decision.ruleToken;
    requiredRole = decision.targetRole;
    if (decision.decision == 'auto_approve') {
      status = 'approved';
      routeTrace = RuleTrace(
        action: 'route_approval',
        reasoning: decision.reasoning,
        confidence: 1.0,
        ruleFired: decision.ruleToken,
        inputSnapshot: jsonEncode({'amount_cents': parsed.amountCents}),
        outputSnapshot: jsonEncode({
          'decision': 'auto_approve',
          'approver_role': 'auto',
          'rule': decision.ruleToken,
        }),
      );
    } else {
      status = 'awaiting_approval';
      routeTrace = RuleTrace(
        action: 'route_approval',
        reasoning: decision.reasoning,
        confidence: 1.0,
        ruleFired: decision.ruleToken,
        inputSnapshot: jsonEncode({
          'amount_cents': parsed.amountCents,
          'is_new_vendor': validation.isNewVendor,
        }),
        outputSnapshot: jsonEncode({
          'decision': 'routed',
          'approver_role': decision.targetRole,
          'rule': decision.ruleToken,
        }),
      );
    }
    traces.add(routeTrace);
  }

  if (status == 'needs_review') {
    traces.add(RuleTrace(
      action: 'finalize',
      reasoning: 'Validation controls failed or hold required; invoice routed to needs_review.',
      confidence: 1.0,
      ruleFired: 'validation_failed',
      inputSnapshot: jsonEncode({
        'blocking_rules': issues
            .where((i) => i.isBlocking)
            .map((i) => i.ruleFired)
            .whereType<String>()
            .toList(),
      }),
      outputSnapshot: jsonEncode({'status': 'needs_review'}),
    ));
  } else if (status == 'approved') {
    traces.add(RuleTrace(
      action: 'finalize',
      reasoning: 'All deterministic controls passed; auto-approved within threshold.',
      confidence: 1.0,
      ruleFired: 'auto_approve',
      inputSnapshot: jsonEncode({'amount_cents': parsed.amountCents}),
      outputSnapshot: jsonEncode({'status': 'approved'}),
    ));
  } else if (status == 'awaiting_approval') {
    traces.add(RuleTrace(
      action: 'finalize',
      reasoning:
          'All deterministic controls passed; routed to $requiredRole approval ($approvalToken).',
      confidence: 1.0,
      ruleFired: approvalToken,
      inputSnapshot: jsonEncode({'amount_cents': parsed.amountCents}),
      outputSnapshot: jsonEncode({
        'status': 'awaiting_approval',
        'required_role': requiredRole,
      }),
    ));
  }

  final brief = buildTriageBrief(
    status: status,
    issues: issues,
    approvalRuleToken: approvalToken,
    requiredRole: requiredRole,
  );

  return EngineOutput(
    documentType: 'invoice',
    status: status,
    parsed: parsed,
    issues: issues,
    traces: traces,
    brief: brief,
    approvalRuleToken: approvalToken,
    requiredRole: requiredRole,
    isNewVendor: validation.isNewVendor,
    bankFingerprintInput: drift.fingerprintKey,
    computedBankFingerprint: drift.fingerprint,
    confidence: issues.any((i) => i.isBlocking) ? 0.9 : 1.0,
  );
}

/// Deterministic offline stub mode alias (same code path, no external runtime).
EngineOutput runDeterministicStub(EngineInput input) =>
    runDeterministicPipeline(input);

void _collectStrings(Object? value, List<String> out) {
  if (value == null) return;
  if (value is String) {
    if (value.isNotEmpty) out.add(value);
  } else if (value is Map) {
    for (final v in value.values) {
      _collectStrings(v, out);
    }
  } else if (value is List) {
    for (final v in value) {
      _collectStrings(v, out);
    }
  }
}
