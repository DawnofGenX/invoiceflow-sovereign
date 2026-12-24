import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/ledger.dart';
import '../services/auth_service.dart';
import '../services/ledger_service.dart';
import '../services/serialization.dart';

class AuditEndpoint extends Endpoint {
  static Future<Invoice> _requireInvoice(
    Session session,
    int workspaceId,
    int invoiceId,
  ) async {
    final invoice = await Invoice.db.findFirstRow(
      session,
      where: (t) => t.id.equals(invoiceId) & t.workspaceId.equals(workspaceId),
    );
    if (invoice == null) {
      throw ApiException(
        code: 'NOT_FOUND',
        message: 'Invoice $invoiceId not found.',
      );
    }
    return invoice;
  }

  Future<String> listEntries(
    Session session,
    String token, {
    int? invoiceId,
  }) async {
    final ctx = await AuthService.require(session, token);
    if (invoiceId != null) {
      await _requireInvoice(session, ctx.workspaceId, invoiceId);
    }
    final entries = await AuditEntry.db.find(
      session,
      where: invoiceId == null
          ? (t) => t.workspaceId.equals(ctx.workspaceId)
          : (t) =>
                t.workspaceId.equals(ctx.workspaceId) &
                t.invoiceId.equals(invoiceId),
      orderBy: (t) => t.seq.asc(),
    );
    return jsonEncode(entries.map(auditEntryMap).toList());
  }

  Future<String> verifyLedger(Session session, String token) async {
    final ctx = await AuthService.require(session, token);
    final entries = await LedgerService.allEntries(session, ctx.workspaceId);
    final report = verifyChain(
      entries.map(LedgerService.auditEntryToChainMap).toList(),
    );
    final cps = await LedgerCheckpoint.db.find(
      session,
      where: (t) => t.workspaceId.equals(ctx.workspaceId),
      orderBy: (t) => t.id.desc(),
      limit: 1,
    );
    var checkpointOk = true;
    String? checkpointError;
    if (cps.isNotEmpty) {
      try {
        final decoded =
            jsonDecode(cps.first.signatureJson) as Map<String, dynamic>;
        checkpointOk = verifyCheckpoint(decoded);
        if (!checkpointOk) {
          checkpointError = 'latest checkpoint signature invalid';
        }
      } catch (e) {
        checkpointOk = false;
        checkpointError = 'checkpoint parse error: $e';
      }
    }
    return jsonEncode({
      'ok': report.ok && checkpointOk,
      'head_seq': report.headSeq,
      'head_entry_hash': report.headEntryHash,
      'broken_seq': report.brokenSeq,
      'broken_entry_ref': report.brokenEntryRef,
      'reason': report.reason ?? checkpointError,
      'checkpoint_ok': checkpointOk,
    });
  }

  Future<String> metrics(Session session, String token) async {
    final ctx = await AuthService.require(session, token);
    final invoices = await Invoice.db.find(
      session,
      where: (t) => t.workspaceId.equals(ctx.workspaceId),
    );
    final byStatus = <String, int>{};
    var totalAmount = 0;
    for (final i in invoices) {
      final s = statusToken(i.status);
      byStatus[s] = (byStatus[s] ?? 0) + 1;
      totalAmount += i.amountCents;
    }
    final ledgerEntries = await AuditEntry.db.count(
      session,
      where: (t) => t.workspaceId.equals(ctx.workspaceId),
    );
    return jsonEncode({
      'total_invoices': invoices.length,
      'by_status': byStatus,
      'total_amount_cents': totalAmount,
      'auto_approved':
          (byStatus['payment_scheduled'] ?? 0) + (byStatus['approved'] ?? 0),
      'needs_review': byStatus['needs_review'] ?? 0,
      'awaiting_approval': byStatus['awaiting_approval'] ?? 0,
      'ledger_entries': ledgerEntries,
    });
  }

  /// Live audit feed: initial recent entries + new rows broadcast via
  /// session.messages (in-process on Starter plan, no Redis needed).
  Stream<AuditEntry> auditStream(
    Session session,
    String token, {
    int? invoiceId,
  }) async* {
    final ctx = await AuthService.require(session, token);
    if (invoiceId != null) {
      await _requireInvoice(session, ctx.workspaceId, invoiceId);
    }
    final live = session.messages.createStream<AuditEntry>(liveAuditChannel);
    final recent = await AuditEntry.db.find(
      session,
      where: invoiceId == null
          ? (t) => t.workspaceId.equals(ctx.workspaceId)
          : (t) =>
                t.workspaceId.equals(ctx.workspaceId) &
                t.invoiceId.equals(invoiceId),
      orderBy: (t) => t.seq.desc(),
      limit: 60,
    );
    for (final e in recent.reversed) {
      yield e;
    }
    await for (final e in live) {
      if (e.workspaceId == ctx.workspaceId &&
          (invoiceId == null || e.invoiceId == invoiceId)) {
        yield e;
      }
    }
  }
}
