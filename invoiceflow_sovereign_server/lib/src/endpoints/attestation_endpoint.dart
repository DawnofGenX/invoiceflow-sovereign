import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/auth_service.dart';
import '../services/ledger_service.dart';

class AttestationEndpoint extends Endpoint {
  Future<String> getAttestation(
    Session session,
    String token, {
    int? invoiceId,
  }) async {
    final ctx = await AuthService.require(session, token);
    final att = await LedgerService.buildCurrentAttestation(
      session,
      ctx.workspaceId,
    );
    final payload = Map<String, dynamic>.from(att);
    if (invoiceId != null) {
      final invoice = await Invoice.db.findFirstRow(
        session,
        where: (t) =>
            t.id.equals(invoiceId) & t.workspaceId.equals(ctx.workspaceId),
      );
      if (invoice == null) {
        throw ApiException(
          code: 'NOT_FOUND',
          message: 'Invoice $invoiceId not found.',
        );
      }
      payload['scope'] = 'invoice:$invoiceId';
    }
    return jsonEncode(payload);
  }
}
