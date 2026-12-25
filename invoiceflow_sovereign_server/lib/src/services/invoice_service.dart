import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../engine/approval.dart' as engine_approval;
import '../engine/bank_drift.dart';
import '../engine/engine_types.dart';
import '../engine/parser.dart';
import '../engine/pipeline.dart';
import '../generated/protocol.dart';
import 'auth_service.dart';
import 'ledger_service.dart';

class InvoiceService {
  static List<Map<String, dynamic>> _decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    final d = jsonDecode(raw);
    if (d is List) {
      return d.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  static List<LineItem> _lineItemsFromJson(String? raw) {
    final out = <LineItem>[];
    for (final m in _decodeList(raw)) {
      final desc = (m['description'] ?? m['desc'] ?? '').toString();
      final qty = m['quantity'] is num
          ? (m['quantity'] as num).toDouble()
          : double.tryParse(m['quantity']?.toString() ?? '') ?? 0.0;
      final unit = m.containsKey('unit_price_cents')
          ? (parseCents(m['unit_price_cents']) ?? 0)
          : (parseMoneyToCents(m['unit_price'] ?? m['unitPrice']) ?? 0);
      final total = m.containsKey('total_cents')
          ? (parseCents(m['total_cents']) ?? 0)
          : (parseMoneyToCents(m['total']) ?? 0);
      out.add(
        LineItem(
          description: desc,
          quantity: qty,
          unitPriceCents: unit,
          totalCents: total,
        ),
      );
    }
    return out;
  }

  static VendorContext _vendorCtx(Vendor v) => VendorContext(
    name: v.name,
    bankName: v.bankName,
    bankAccountLast4: v.bankAccountLast4,
    bankFingerprint: v.bankFingerprint,
    bankBaselineStatus: v.bankBaselineStatus == BankBaselineStatus.locked
        ? 'locked'
        : 'unverified_legacy',
    isEstablished: v.isEstablished,
    bankVerifiedAt: v.bankVerifiedAt?.toIso8601String(),
  );

  static Future<EngineInput> buildEngineInput(
    Session session, {
    required int workspaceId,
    required String fileName,
    String? rawText,
    Map<String, dynamic>? structured,
    LayoutDocument? layout,
  }) async {
    final preview = InvoiceParser.parse(
      EngineInput(
        fileName: fileName,
        rawText: rawText,
        structured: structured,
        layout: layout,
      ),
    );

    Vendor? vendor;
    final vName = preview.vendorName;
    if (vName != null && vName.trim().isNotEmpty) {
      vendor = await Vendor.db.findFirstRow(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) &
            t.normalizedName.equals(normAlnum(vName)),
      );
      vendor ??= await Vendor.db.insertRow(
        session,
        Vendor(
          workspaceId: workspaceId,
          name: vName.trim(),
          normalizedName: normAlnum(vName),
          bankName: preview.bankName,
          bankAccountLast4: bankAccountLast4(preview.bankAccount),
          bankBaselineStatus: BankBaselineStatus.unverified_legacy,
          isEstablished: false,
        ),
      );
    }

    final invoices = await Invoice.db.find(
      session,
      where: (t) => t.workspaceId.equals(workspaceId),
      orderBy: (t) => t.id.asc(),
    );
    final existing = invoices
        .map(
          (i) => ExistingInvoice(
            invoiceNumber: i.invoiceNumber,
            vendorName: i.vendorName,
            amountCents: i.amountCents,
            status: _statusToken(i.status),
          ),
        )
        .toList();

    final poRows = await PurchaseOrder.db.find(
      session,
      where: (t) => t.workspaceId.equals(workspaceId),
      orderBy: (t) => t.id.asc(),
    );
    final pos = poRows
        .map(
          (p) => PurchaseOrderInfo(
            poNumber: p.poNumber,
            vendorName: p.vendorName,
            items: _lineItemsFromJson(p.itemsJson),
            totalCents: p.totalCents,
          ),
        )
        .toList();

    final ruleRows = await ApprovalRule.db.find(
      session,
      where: (t) => t.workspaceId.equals(workspaceId) & t.active.equals(true),
      orderBy: (t) => t.priority.asc(),
    );
    final rules = ruleRows
        .map(
          (r) => ApprovalRuleInfo(
            name: r.name,
            ruleToken: r.ruleToken,
            minAmountCents: r.minAmountCents,
            maxAmountCents: r.maxAmountCents,
            approverRole: r.approverRole,
            priority: r.priority,
          ),
        )
        .toList();

    return EngineInput(
      fileName: fileName,
      rawText: rawText,
      structured: structured,
      layout: layout,
      vendor: vendor == null ? null : _vendorCtx(vendor),
      existingInvoices: existing,
      purchaseOrders: pos,
      approvalRules: rules,
    );
  }

  static String _statusToken(InvoiceStatus s) => switch (s) {
    InvoiceStatus.approved => 'approved',
    InvoiceStatus.payment_scheduled => 'payment_scheduled',
    InvoiceStatus.paid => 'paid',
    InvoiceStatus.rejected => 'rejected',
    InvoiceStatus.needs_review => 'needs_review',
    InvoiceStatus.awaiting_approval => 'awaiting_approval',
    InvoiceStatus.error => 'error',
    _ => 'pending',
  };

  static InvoiceStatus _dbStatus(String engineStatus) => switch (engineStatus) {
    'approved' => InvoiceStatus.payment_scheduled,
    'needs_review' => InvoiceStatus.needs_review,
    'awaiting_approval' => InvoiceStatus.awaiting_approval,
    'rejected' => InvoiceStatus.rejected,
    _ => InvoiceStatus.error,
  };

  /// Ingest an invoice document through the rules pipeline (including the
  /// local pure-CPU semantic screen), persist it, write every rule trace to the
  /// hash-chained audit ledger, and sign a checkpoint. No external AI calls are
  /// possible in this path.
  static Future<Invoice> processInvoice(
    Session session, {
    required int workspaceId,
    required String fileName,
    String? rawText,
    Map<String, dynamic>? structured,
    LayoutDocument? layout,
    Map<String, dynamic>? ingestDiagnostics,
    required String actor,
    required String actorRole,
    bool signCheckpointAfter = true,
  }) async {
    final input = await buildEngineInput(
      session,
      workspaceId: workspaceId,
      fileName: fileName,
      rawText: rawText,
      structured: structured,
      layout: layout,
    );
    final out = runDeterministicPipeline(input);
    final p = out.parsed;

    // Guarantee vendor baseline fields are captured for newly created vendors.
    final vName = p.vendorName;
    Vendor? vendor;
    if (vName != null && vName.trim().isNotEmpty) {
      vendor = await Vendor.db.findFirstRow(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) &
            t.normalizedName.equals(normAlnum(vName)),
      );
    }

    final now = DateTime.now().toUtc();
    final invoice = await Invoice.db.insertRow(
      session,
      Invoice(
        workspaceId: workspaceId,
        invoiceNumber: p.invoiceNumber ?? '',
        vendorName: p.vendorName ?? vendor?.name ?? 'Unknown vendor',
        vendorEmail: p.vendorEmail,
        amountCents: p.amountCents,
        currency: p.currency,
        taxAmountCents: p.taxAmountCents,
        invoiceDate: p.invoiceDate,
        dueDate: p.dueDate,
        poNumber: p.poNumber,
        bankName: p.bankName,
        bankAccount: p.bankAccount,
        bankAccountLast4: bankAccountLast4(p.bankAccount),
        bankFingerprint: out.computedBankFingerprint,
        lineItemsJson: jsonEncode(p.lineItems.map((e) => e.toJson()).toList()),
        rawText: p.rawText,
        sourceFileName: fileName,
        documentType: out.documentType,
        status: _dbStatus(out.status),
        extractedFieldsJson: jsonEncode({
          'invoice_number': p.invoiceNumber,
          'vendor_name': p.vendorName,
          'amount_cents': p.amountCents,
          'currency': p.currency,
          'tax_amount_cents': p.taxAmountCents,
          'invoice_date': p.invoiceDate?.toIso8601String(),
          'due_date': p.dueDate?.toIso8601String(),
          'po_number': p.poNumber,
          'bank_name': p.bankName,
          'bank_account_last4': bankAccountLast4(p.bankAccount),
          if (p.fieldProvenance.isNotEmpty)
            'field_provenance': p.fieldProvenance,
          if (ingestDiagnostics != null)
            'ingest_diagnostics': ingestDiagnostics,
        }),
        issuesJson: jsonEncode(out.issues.map((e) => e.toJson()).toList()),
        brief: out.brief,
        createdAt: now,
        updatedAt: now,
      ),
    );

    // Persist every trace to the tamper-evident ledger. Automated pipeline
    // entries are attributed to the deterministic engine, not the human who
    // happened to upload the document.
    const engineActor = 'system@deterministic-engine';
    const engineRole = 'engine';
    for (final t in out.traces) {
      await LedgerService.appendAudit(
        session,
        workspaceId: workspaceId,
        invoiceId: invoice.id,
        actor: engineActor,
        actorRole: engineRole,
        action: t.action,
        reasoning: t.reasoning,
        confidence: t.confidence,
        ruleFired: t.ruleFired,
        inputSnapshot: t.inputSnapshot,
        outputSnapshot: t.outputSnapshot,
        durationMs: t.durationMs,
      );
    }

    // Auto-approved invoices move to mock payment scheduled (no money movement).
    if (out.status == 'approved') {
      await LedgerService.appendAudit(
        session,
        workspaceId: workspaceId,
        invoiceId: invoice.id,
        actor: engineActor,
        actorRole: engineRole,
        action: 'schedule_mock_payment',
        reasoning:
            'Invoice auto-approved; transitioned to mock payment_scheduled status. Money movement is strictly out of scope.',
        confidence: 1.0,
        ruleFired: 'mock_payment_scheduled',
        inputSnapshot: jsonEncode({'amount_cents': p.amountCents}),
        outputSnapshot: jsonEncode({
          'status': 'payment_scheduled',
          'mock': true,
        }),
      );
    }

    // Awaiting approval: create pending approval request.
    if (out.status == 'awaiting_approval') {
      await ApprovalRequest.db.insertRow(
        session,
        ApprovalRequest(
          workspaceId: workspaceId,
          invoiceId: invoice.id!,
          ruleToken: out.approvalRuleToken ?? 'manager',
          requiredRole: out.requiredRole ?? 'manager',
          createdAt: now,
        ),
      );
    }

    if (signCheckpointAfter) {
      await LedgerService.signCheckpoint(
        session,
        workspaceId,
        'invoice:${invoice.id}',
      );
    }

    final refreshed = await Invoice.db.findFirstRow(
      session,
      where: (t) =>
          t.id.equals(invoice.id!) & t.workspaceId.equals(workspaceId),
    );
    return refreshed ?? invoice;
  }

  static Future<Invoice> _requireInvoice(
    Session session,
    int workspaceId,
    int invoiceId,
  ) async {
    final inv = await Invoice.db.findFirstRow(
      session,
      where: (t) => t.id.equals(invoiceId) & t.workspaceId.equals(workspaceId),
    );
    if (inv == null) {
      throw ApiException(
        code: 'NOT_FOUND',
        message: 'Invoice $invoiceId not found.',
      );
    }
    return inv;
  }

  static Future<Invoice> approve(
    Session session,
    AuthContext ctx,
    int invoiceId,
  ) async {
    final inv = await _requireInvoice(session, ctx.workspaceId, invoiceId);
    if (inv.status != InvoiceStatus.awaiting_approval) {
      throw ApiException(
        code: 'INVALID_STATE',
        message:
            'Invoice $invoiceId is not awaiting approval (status=${_statusToken(inv.status)}).',
      );
    }
    final req = await ApprovalRequest.db.findFirstRow(
      session,
      where: (t) =>
          t.workspaceId.equals(ctx.workspaceId) &
          t.invoiceId.equals(invoiceId) &
          (t.status.equals(ApprovalStatus.pending)),
    );
    if (req == null) {
      throw ApiException(
        code: 'NO_PENDING_APPROVAL',
        message: 'No pending approval request for invoice $invoiceId.',
      );
    }
    final now = DateTime.now().toUtc();
    await ApprovalRequest.db.updateRow(
      session,
      req
        ..status = ApprovalStatus.approved
        ..decidedBy = ctx.user.email
        ..decidedAt = now,
    );
    await LedgerService.appendAudit(
      session,
      workspaceId: ctx.workspaceId,
      invoiceId: invoiceId,
      actor: ctx.user.email,
      actorRole: ctx.role,
      action: 'approve',
      reasoning:
          'Manager ${ctx.user.email} approved invoice ${inv.invoiceNumber} (rule ${req.ruleToken}, required ${req.requiredRole}).',
      confidence: 1.0,
      ruleFired: 'human_approval',
      inputSnapshot: jsonEncode({
        'invoice_id': invoiceId,
        'rule_token': req.ruleToken,
      }),
      outputSnapshot: jsonEncode({
        'request_status': 'approved',
        'status': 'payment_scheduled',
      }),
    );
    final updated = await Invoice.db.updateRow(
      session,
      inv
        ..status = InvoiceStatus.payment_scheduled
        ..updatedAt = now,
    );
    await LedgerService.signCheckpoint(
      session,
      ctx.workspaceId,
      'invoice:$invoiceId',
    );
    return updated;
  }

  static Future<Invoice> reject(
    Session session,
    AuthContext ctx,
    int invoiceId,
    String reason,
  ) async {
    final inv = await _requireInvoice(session, ctx.workspaceId, invoiceId);
    if (inv.status != InvoiceStatus.awaiting_approval &&
        inv.status != InvoiceStatus.needs_review) {
      throw ApiException(
        code: 'INVALID_STATE',
        message:
            'Invoice $invoiceId cannot be rejected from status ${_statusToken(inv.status)}.',
      );
    }
    final now = DateTime.now().toUtc();
    final req = await ApprovalRequest.db.findFirstRow(
      session,
      where: (t) =>
          t.workspaceId.equals(ctx.workspaceId) &
          t.invoiceId.equals(invoiceId) &
          (t.status.equals(ApprovalStatus.pending)),
    );
    if (req != null) {
      await ApprovalRequest.db.updateRow(
        session,
        req
          ..status = ApprovalStatus.rejected
          ..decidedBy = ctx.user.email
          ..reason = reason
          ..decidedAt = now,
      );
    }
    await LedgerService.appendAudit(
      session,
      workspaceId: ctx.workspaceId,
      invoiceId: invoiceId,
      actor: ctx.user.email,
      actorRole: ctx.role,
      action: 'reject',
      reasoning:
          'Manager ${ctx.user.email} rejected invoice ${inv.invoiceNumber}: ${reason.trim().isEmpty ? 'no reason supplied' : reason.trim()}',
      confidence: 1.0,
      ruleFired: 'human_rejection',
      inputSnapshot: jsonEncode({'invoice_id': invoiceId, 'reason': reason}),
      outputSnapshot: jsonEncode({'status': 'rejected'}),
    );
    final updated = await Invoice.db.updateRow(
      session,
      inv
        ..status = InvoiceStatus.rejected
        ..updatedAt = now,
    );
    await LedgerService.signCheckpoint(
      session,
      ctx.workspaceId,
      'invoice:$invoiceId',
    );
    return updated;
  }

  static Future<Invoice> hold(
    Session session,
    AuthContext ctx,
    int invoiceId,
    String reason,
  ) async {
    final inv = await _requireInvoice(session, ctx.workspaceId, invoiceId);
    if (inv.status != InvoiceStatus.awaiting_approval &&
        inv.status != InvoiceStatus.needs_review) {
      throw ApiException(
        code: 'INVALID_STATE',
        message:
            'Hold is only allowed for awaiting_approval or needs_review invoices (status=${_statusToken(inv.status)}).',
      );
    }
    final now = DateTime.now().toUtc();
    await LedgerService.appendAudit(
      session,
      workspaceId: ctx.workspaceId,
      invoiceId: invoiceId,
      actor: ctx.user.email,
      actorRole: ctx.role,
      action: 'hold',
      reasoning:
          '${ctx.role} ${ctx.user.email} placed invoice ${inv.invoiceNumber} on hold: ${reason.trim().isEmpty ? 'manual review' : reason.trim()}',
      confidence: 1.0,
      ruleFired: 'human_hold',
      inputSnapshot: jsonEncode({'invoice_id': invoiceId, 'reason': reason}),
      outputSnapshot: jsonEncode({'status': 'needs_review'}),
    );
    final updated = await Invoice.db.updateRow(
      session,
      inv
        ..status = InvoiceStatus.needs_review
        ..updatedAt = now,
    );
    await LedgerService.signCheckpoint(
      session,
      ctx.workspaceId,
      'invoice:$invoiceId',
    );
    return updated;
  }

  /// Manager waiver for needs_review holds. Mandatory reason (>= 10 chars).
  /// Prompt-injection waivers write a dedicated `prompt_injection_waived` entry
  /// while preserving all prior audit entries intact.
  static Future<Invoice> waive(
    Session session,
    AuthContext ctx,
    int invoiceId,
    String reason,
  ) async {
    final inv = await _requireInvoice(session, ctx.workspaceId, invoiceId);
    if (inv.status != InvoiceStatus.needs_review) {
      throw ApiException(
        code: 'INVALID_STATE',
        message:
            'Only invoices in needs_review can be waived (status=${_statusToken(inv.status)}).',
      );
    }
    final trimmed = reason.trim();
    if (trimmed.length < 10) {
      throw ApiException(
        code: 'WAIVER_REASON_TOO_SHORT',
        message: 'A reason of at least 10 characters is required.',
      );
    }
    final issues = _decodeList(inv.issuesJson);
    final tokens = issues
        .map((i) => (i['rule_fired'] ?? i['ruleFired'] ?? '').toString())
        .where((s) => s.isNotEmpty)
        .toSet();

    // Legacy bank baseline must be verified before waiving that hold.
    if (tokens.contains('bank_baseline_verification_required')) {
      final v = await Vendor.db.findFirstRow(
        session,
        where: (t) =>
            t.workspaceId.equals(ctx.workspaceId) &
            t.normalizedName.equals(normAlnum(inv.vendorName)),
      );
      if (v == null || v.bankBaselineStatus != BankBaselineStatus.locked) {
        throw ApiException(
          code: 'BASELINE_NOT_VERIFIED',
          message:
              'Verify the legacy vendor bank baseline before waiving this hold.',
        );
      }
    }

    final now = DateTime.now().toUtc();
    await Waiver.db.insertRow(
      session,
      Waiver(
        workspaceId: ctx.workspaceId,
        invoiceId: invoiceId,
        managerEmail: ctx.user.email,
        reason: trimmed,
        ruleToken: tokens.contains('prompt_injection_check')
            ? 'prompt_injection_check'
            : (tokens.contains('semantic_injection_check')
                  ? 'semantic_injection_check'
                  : (tokens.isEmpty ? 'manual_review' : tokens.first)),
        createdAt: now,
      ),
    );

    await LedgerService.appendAudit(
      session,
      workspaceId: ctx.workspaceId,
      invoiceId: invoiceId,
      actor: ctx.user.email,
      actorRole: ctx.role,
      action: 'exception_override',
      reasoning:
          'Manager ${ctx.user.email} waived hold(s) [${tokens.join(', ')}] on invoice ${inv.invoiceNumber}. Reason: $trimmed',
      confidence: 1.0,
      ruleFired: 'human_override',
      inputSnapshot: jsonEncode({
        'invoice_id': invoiceId,
        'failed_rules': tokens.toList(),
      }),
      outputSnapshot: jsonEncode({'waived': true, 'reason': trimmed}),
    );

    if (tokens.contains('prompt_injection_check')) {
      await LedgerService.appendAudit(
        session,
        workspaceId: ctx.workspaceId,
        invoiceId: invoiceId,
        actor: ctx.user.email,
        actorRole: ctx.role,
        action: 'waiver_decision',
        reasoning:
            'Prompt-injection hold waived by manager ${ctx.user.email} with recorded reason: $trimmed. Prior audit entries are preserved unaltered.',
        confidence: 1.0,
        ruleFired: 'prompt_injection_waived',
        inputSnapshot: jsonEncode({'invoice_id': invoiceId}),
        outputSnapshot: jsonEncode({'waiver_reason': trimmed}),
      );
    }

    if (tokens.contains('semantic_injection_check')) {
      await LedgerService.appendAudit(
        session,
        workspaceId: ctx.workspaceId,
        invoiceId: invoiceId,
        actor: ctx.user.email,
        actorRole: ctx.role,
        action: 'waiver_decision',
        reasoning:
            'Semantic-injection hold waived by manager ${ctx.user.email} with recorded reason: $trimmed. Prior audit entries and local-model score are preserved unaltered.',
        confidence: 1.0,
        ruleFired: 'semantic_injection_waived',
        inputSnapshot: jsonEncode({
          'invoice_id': invoiceId,
          'model_id': 'invoiceflow-semantic-guard-distil-v1',
        }),
        outputSnapshot: jsonEncode({'waiver_reason': trimmed}),
      );
    }

    // Waiving a hold resolves the exception; the normal tiered approval rules
    // still apply. A manager waiver satisfies auto/manager tiers, but admin/dual
    // amounts must still route to awaiting_approval (never jump to payment).
    final decision = engine_approval.decideApproval(
      amountCents: inv.amountCents,
      isNewVendor: false,
      vendorName: inv.vendorName,
      rules: engine_approval.defaultApprovalRules,
    );
    InvoiceStatus newStatus;
    if (decision.targetRole == 'auto' || decision.targetRole == 'manager') {
      newStatus = InvoiceStatus.payment_scheduled;
      await LedgerService.appendAudit(
        session,
        workspaceId: ctx.workspaceId,
        invoiceId: invoiceId,
        actor: ctx.user.email,
        actorRole: ctx.role,
        action: 'schedule_mock_payment',
        reasoning:
            'Waived invoice satisfied ${decision.targetRole} tier (${decision.ruleToken}); moved to mock payment_scheduled status. Money movement is out of scope.',
        confidence: 1.0,
        ruleFired: 'mock_payment_scheduled',
        inputSnapshot: jsonEncode({
          'invoice_id': invoiceId,
          'tier': decision.targetRole,
        }),
        outputSnapshot: jsonEncode({
          'status': 'payment_scheduled',
          'mock': true,
        }),
      );
    } else {
      newStatus = InvoiceStatus.awaiting_approval;
      await ApprovalRequest.db.insertRow(
        session,
        ApprovalRequest(
          workspaceId: ctx.workspaceId,
          invoiceId: invoiceId,
          ruleToken: decision.ruleToken,
          requiredRole: decision.targetRole,
          createdAt: now,
        ),
      );
      await LedgerService.appendAudit(
        session,
        workspaceId: ctx.workspaceId,
        invoiceId: invoiceId,
        actor: ctx.user.email,
        actorRole: ctx.role,
        action: 'route_approval',
        reasoning:
            'Waived invoice amount ${formatCents(inv.amountCents)} still requires ${decision.targetRole} approval under rule ${decision.ruleToken}; routed to awaiting_approval.',
        confidence: 1.0,
        ruleFired: decision.ruleToken,
        inputSnapshot: jsonEncode({
          'invoice_id': invoiceId,
          'amount_cents': inv.amountCents,
        }),
        outputSnapshot: jsonEncode({
          'status': 'awaiting_approval',
          'required_role': decision.targetRole,
        }),
      );
    }

    final updated = await Invoice.db.updateRow(
      session,
      inv
        ..status = newStatus
        ..updatedAt = now,
    );
    await LedgerService.signCheckpoint(
      session,
      ctx.workspaceId,
      'invoice:$invoiceId',
    );
    return updated;
  }

  /// One-time legacy bank baseline verification by a manager.
  static Future<Vendor> verifyBankBaseline(
    Session session,
    AuthContext ctx,
    int vendorId,
  ) async {
    final vendor = await Vendor.db.findFirstRow(
      session,
      where: (t) =>
          t.id.equals(vendorId) & t.workspaceId.equals(ctx.workspaceId),
    );
    if (vendor == null) {
      throw ApiException(
        code: 'NOT_FOUND',
        message: 'Vendor $vendorId not found.',
      );
    }
    if (vendor.bankBaselineStatus == BankBaselineStatus.locked) {
      throw ApiException(
        code: 'BASELINE_ALREADY_LOCKED',
        message:
            'Vendor ${vendor.name} already has a locked bank baseline; one-time verification is not allowed again.',
      );
    }
    final latest = await Invoice.db.findFirstRow(
      session,
      where: (t) =>
          t.workspaceId.equals(ctx.workspaceId) &
          t.vendorName.equals(vendor.name),
      orderBy: (t) => t.id.desc(),
    );
    if (latest == null ||
        latest.bankAccount == null ||
        latest.bankAccount!.isEmpty) {
      throw ApiException(
        code: 'NO_BANK_DETAILS',
        message:
            'No invoice with bank details found for vendor ${vendor.name}.',
      );
    }
    final fp = computeBankFingerprint(latest.bankName, latest.bankAccount);
    if (fp == null) {
      throw ApiException(
        code: 'BANK_FINGERPRINT_FAILED',
        message: 'Unable to compute bank fingerprint.',
      );
    }
    final now = DateTime.now().toUtc();
    final updated = await Vendor.db.updateRow(
      session,
      vendor
        ..bankName = latest.bankName
        ..bankAccountLast4 = bankAccountLast4(latest.bankAccount)
        ..bankFingerprint = fp
        ..bankBaselineStatus = BankBaselineStatus.locked
        ..isEstablished = true
        ..bankVerifiedAt = now,
    );
    await LedgerService.appendAudit(
      session,
      workspaceId: ctx.workspaceId,
      invoiceId: latest.id,
      actor: ctx.user.email,
      actorRole: ctx.role,
      action: 'verify_bank_baseline',
      reasoning:
          'Manager ${ctx.user.email} verified and locked first observed bank baseline for legacy vendor ${vendor.name} (fingerprint ${fp.substring(0, 16)}…).',
      confidence: 1.0,
      ruleFired: 'bank_baseline_locked',
      inputSnapshot: jsonEncode({
        'vendor_id': vendorId,
        'invoice_id': latest.id,
      }),
      outputSnapshot: jsonEncode({
        'bank_baseline_status': 'locked',
        'fingerprint_prefix': fp.substring(0, 16),
      }),
    );
    await LedgerService.signCheckpoint(
      session,
      ctx.workspaceId,
      'vendor:$vendorId',
    );
    return updated;
  }

  static List<Map<String, dynamic>> decodeIssues(String? raw) =>
      _decodeList(raw);
  static List<Map<String, dynamic>> decodeLineItems(String? raw) =>
      _decodeList(raw);
  static List<ApprovalRuleInfo> defaultRulesAsInfo() =>
      engine_approval.defaultApprovalRules;
}
