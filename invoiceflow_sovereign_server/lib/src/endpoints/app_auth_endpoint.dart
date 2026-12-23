import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../ai/semantic_guard.dart';
import '../generated/protocol.dart';
import '../services/auth_service.dart';
import '../services/ledger_service.dart';
import '../services/seed_service.dart';
import '../services/serialization.dart';

/// Demo session endpoints (server-verified opaque tokens with RBAC roles).
/// Named AppAuthEndpoint to avoid clashing with client.auth (auth module).
class AppAuthEndpoint extends Endpoint {
  /// One-click demo login for operator / manager / auditor seeded users.
  Future<String> demoLogin(Session session, String role) async {
    await SeedService.ensureSeeded(session);
    final token = await AuthService.demoLogin(session, role);
    final appRole = roleFromToken(role);
    final users = await AppUser.db.find(
      session,
      where: (t) => t.role.equals(appRole) & t.active.equals(true),
      limit: 1,
    );
    final user = users.first;
    final expires = DateTime.now().toUtc().add(const Duration(days: 7));
    return jsonEncode({
      'token': token,
      'user': userMap(user),
      'expires_at': expires.toIso8601String(),
    });
  }

  Future<String> listDemoUsers(Session session) async {
    final users = await AppUser.db.find(
      session,
      orderBy: (t) => t.id.asc(),
    );
    return jsonEncode(users.map(userMap).toList());
  }

  Future<String> logout(Session session, String token) async {
    final ok = await AuthService.logout(session, token);
    return jsonEncode({'ok': ok});
  }

  Future<String> me(Session session, String token) async {
    final ctx = await AuthService.require(session, token);
    return jsonEncode({'user': userMap(ctx.user), 'role': ctx.role});
  }

  /// Lightweight health/attestation honesty check (does not require auth).
  Future<String> health(Session session) async {
    final head = await LedgerService.ledgerHead(session);
    return jsonEncode({
      'ok': true,
      'service': 'invoiceflow-sovereign',
      'engine_id': 'deterministic-rules-v1',
      'local_ai_model': SemanticGuardEngine.metadata(),
      'external_ai_calls': 0,
      'hosting': 'serverpod-cloud (eu-frankfurt)',
      'air_gapped_profile': false,
      'transport_tls': 'platform-controlled',
      'ledger_head': head,
    });
  }
}
