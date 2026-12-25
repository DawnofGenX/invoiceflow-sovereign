import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../engine/engine_types.dart';
import '../engine/pdf_text.dart';
import '../generated/protocol.dart';
import '../services/auth_service.dart';
import '../services/invoice_service.dart';
import '../services/ledger_service.dart';
import '../services/seed_service.dart';
import '../services/serialization.dart';

class InvoiceEndpoint extends Endpoint {
  /// Ingest an uploaded JSON or plain-text file (base64 content).
  /// Binary/scanned documents fail closed with local_engine_unavailable.
  Future<String> uploadInvoice(
    Session session,
    String token,
    String fileName,
    String fileBase64,
  ) async {
    final ctx = await AuthService.require(
      session,
      token,
      allowedRoles: const {'operator', 'manager'},
    );
    await SeedService.ensureSeeded(session);
    Map<String, dynamic>? structured;
    String? rawText;
    final lower = fileName.toLowerCase();
    try {
      final bytes = base64.decode(fileBase64);
      if (lower.endsWith('.json')) {
        final decoded = jsonDecode(utf8.decode(bytes));
        if (decoded is Map<String, dynamic>) {
          structured = decoded;
        } else {
          rawText = utf8.decode(bytes);
        }
      } else if (lower.endsWith('.pdf')) {
        final pdf = extractPdfText(bytes);
        if (!pdf.isPdf) {
          throw ApiException(
              code: 'INVALID_PDF',
              message: 'Uploaded .pdf file is not a readable PDF document.');
        }
        if (pdf.encrypted) {
          throw ApiException(
              code: 'PDF_ENCRYPTED',
              message:
                  'Encrypted PDFs are not readable offline; remove the password before upload.');
        }
        if (!pdf.hasText) {
          // Image-only/scanned PDF: fail closed, never call external OCR/AI.
          structured = {'source_format': 'scanned_image'};
          rawText = '';
        } else {
          rawText = pdf.text;
        }
      } else if (lower.endsWith('.png') ||
          lower.endsWith('.jpg') ||
          lower.endsWith('.jpeg') ||
          lower.endsWith('.webp') ||
          lower.endsWith('.bmp')) {
        structured = {'source_format': 'scanned_image'};
        rawText = '';
      } else {
        rawText = utf8.decode(bytes, allowMalformed: true);
      }
    } on ApiException {
      rethrow;
    } on FormatException {
      throw ApiException(code: 'INVALID_FILE_ENCODING', message: 'Upload content must be valid base64-encoded JSON or UTF-8 text.');
    } catch (_) {
      throw ApiException(code: 'INVALID_FILE_CONTENT', message: 'Could not decode uploaded document.');
    }
    final inv = await InvoiceService.processInvoice(
      session,
      workspaceId: ctx.workspaceId,
      fileName: fileName,
      rawText: rawText,
      structured: structured,
      actor: ctx.user.email,
      actorRole: ctx.role,
    );
    return _detailPayload(session, ctx.workspaceId, inv.id!);
  }

  /// Ingest text (and optional transient compact token layout) produced by
  /// local browser OCR for a scanned PDF or image.
  Future<String> uploadOcrText(
    Session session,
    String token,
    String fileName,
    String ocrText, {
    String? ocrDiagnostics,
    String? ocrLayoutJson,
  }) async {
    final ctx = await AuthService.require(
      session,
      token,
      allowedRoles: const {'operator', 'manager'},
    );
    await SeedService.ensureSeeded(session);
    final trimmed = ocrText.trim();
    final layout = LayoutDocument.tryParse(ocrLayoutJson);
    final diagnostics = <String, dynamic>{
      'source': 'browser_ocr',
      'engine': layout?.engine ?? 'browser_ocr (text-only)',
      'ocr_text_chars': trimmed.length,
      if (layout != null) 'layout': layout.summaryDiagnostics(),
      if (layout == null &&
          ocrLayoutJson != null &&
          ocrLayoutJson.trim().isNotEmpty)
        'layout_warning': 'invalid_layout_json',
      if (ocrDiagnostics != null && ocrDiagnostics.trim().isNotEmpty)
        'ocr_diagnostics': ocrDiagnostics.trim(),
    };
    final inv = await InvoiceService.processInvoice(
      session,
      workspaceId: ctx.workspaceId,
      fileName: fileName,
      rawText: trimmed,
      layout: layout,
      ingestDiagnostics: diagnostics,
      actor: ctx.user.email,
      actorRole: ctx.role,
    );
    return _detailPayload(session, ctx.workspaceId, inv.id!);
  }

  Future<String> listInvoices(
    Session session,
    String token, {
    String? status,
  }) async {
    final ctx = await AuthService.require(session, token);
    final rows = await Invoice.db.find(
      session,
      where: (t) => t.workspaceId.equals(ctx.workspaceId),
      orderBy: (t) => t.id.desc(),
    );
    final out = <Map<String, dynamic>>[];
    for (final inv in rows) {
      final m = invoiceMap(inv);
      if (status != null && status.isNotEmpty && m['status'] != status) continue;
      final req = await ApprovalRequest.db.findFirstRow(
        session,
        where: (t) =>
            t.workspaceId.equals(ctx.workspaceId) & t.invoiceId.equals(inv.id),
        orderBy: (t) => t.id.desc(),
      );
      if (req != null) m['approval_request'] = approvalRequestMap(req);
      out.add(m);
    }
    return jsonEncode(out);
  }

  Future<String> getInvoice(Session session, String token, int id) async {
    final ctx = await AuthService.require(session, token);
    return _detailPayload(session, ctx.workspaceId, id);
  }

  Future<String> approve(Session session, String token, int id) async {
    final ctx = await AuthService.require(
      session,
      token,
      allowedRoles: const {'manager'},
    );
    await InvoiceService.approve(session, ctx, id);
    return _detailPayload(session, ctx.workspaceId, id);
  }

  Future<String> reject(
    Session session,
    String token,
    int id,
    String reason,
  ) async {
    final ctx = await AuthService.require(
      session,
      token,
      allowedRoles: const {'manager'},
    );
    await InvoiceService.reject(session, ctx, id, reason);
    return _detailPayload(session, ctx.workspaceId, id);
  }

  Future<String> hold(
    Session session,
    String token,
    int id,
    String reason,
  ) async {
    final ctx = await AuthService.require(
      session,
      token,
      allowedRoles: const {'operator', 'manager'},
    );
    await InvoiceService.hold(session, ctx, id, reason);
    return _detailPayload(session, ctx.workspaceId, id);
  }

  Future<String> waive(
    Session session,
    String token,
    int id,
    String reason,
  ) async {
    final ctx = await AuthService.require(
      session,
      token,
      allowedRoles: const {'manager'},
    );
    await InvoiceService.waive(session, ctx, id, reason);
    return _detailPayload(session, ctx.workspaceId, id);
  }

  Future<String> verifyBankBaseline(
    Session session,
    String token,
    int vendorId,
  ) async {
    final ctx = await AuthService.require(
      session,
      token,
      allowedRoles: const {'manager'},
    );
    final vendor = await InvoiceService.verifyBankBaseline(session, ctx, vendorId);
    return jsonEncode({'vendor': vendorMap(vendor)});
  }

  Future<String> listVendors(Session session, String token) async {
    final ctx = await AuthService.require(session, token);
    final vendors = await Vendor.db.find(
      session,
      where: (t) => t.workspaceId.equals(ctx.workspaceId),
      orderBy: (t) => t.id.asc(),
    );
    return jsonEncode(vendors.map(vendorMap).toList());
  }

  Future<String> _detailPayload(
    Session session,
    int workspaceId,
    int id,
  ) async {
    final inv = await Invoice.db.findFirstRow(
      session,
      where: (t) => t.id.equals(id) & t.workspaceId.equals(workspaceId),
    );
    if (inv == null) throw ApiException(code: 'NOT_FOUND', message: 'Invoice $id not found.');
    final entries = await AuditEntry.db.find(
      session,
      where: (t) => t.workspaceId.equals(workspaceId) & t.invoiceId.equals(id),
      orderBy: (t) => t.seq.asc(),
    );
    final req = await ApprovalRequest.db.findFirstRow(
      session,
      where: (t) => t.workspaceId.equals(workspaceId) & t.invoiceId.equals(id),
      orderBy: (t) => t.id.desc(),
    );
    final vendor = await Vendor.db.findFirstRow(
      session,
      where: (t) =>
          t.workspaceId.equals(workspaceId) &
          t.normalizedName.equals(normAlnum(inv.vendorName)),
    );
    final lastCheckpoint = await LedgerCheckpoint.db.findFirstRow(
      session,
      where: (t) =>
          t.workspaceId.equals(workspaceId) & t.scope.equals('invoice:$id'),
      orderBy: (t) => t.id.desc(),
    );
    final attestation = await LedgerService.buildCurrentAttestation(session, workspaceId);
    return jsonEncode({
      'invoice': invoiceMap(inv),
      'issues': InvoiceService.decodeIssues(inv.issuesJson),
      'audit_entries': entries.map(auditEntryMap).toList(),
      'approval_request': req == null ? null : approvalRequestMap(req),
      'vendor': vendor == null ? null : vendorMap(vendor),
      'checkpoint': lastCheckpoint == null
          ? null
          : {
              'head_seq': lastCheckpoint.headSeq,
              'head_entry_hash': lastCheckpoint.headEntryHash,
              'scope': lastCheckpoint.scope,
              'signature_json': lastCheckpoint.signatureJson,
              'signed_at': iso(lastCheckpoint.signedAt),
            },
      'attestation': attestation,
    });
  }
}
