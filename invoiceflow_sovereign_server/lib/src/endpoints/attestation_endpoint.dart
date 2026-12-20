import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../services/auth_service.dart';
import '../services/ledger_service.dart';

class AttestationEndpoint extends Endpoint {
  Future<String> getAttestation(
    Session session,
    String token, {
    int? invoiceId,
  }) async {
    await AuthService.require(session, token);
    final att = await LedgerService.buildCurrentAttestation(session);
    final payload = Map<String, dynamic>.from(att);
    if (invoiceId != null) payload['scope'] = 'invoice:$invoiceId';
    return jsonEncode(payload);
  }
}
