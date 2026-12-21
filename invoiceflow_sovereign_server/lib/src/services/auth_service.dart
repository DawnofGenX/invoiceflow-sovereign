import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/crypto_primitives.dart';
import 'serialization.dart';

class AuthContext {
  final AppUser user;
  final String role;
  final String token;

  const AuthContext({required this.user, required this.role, required this.token});
}

class AuthService {
  static Future<AppUser?> _userForRole(Session session, String roleTokenName) async {
    final role = roleFromToken(roleTokenName);
    final users = await AppUser.db.find(
      session,
      where: (t) => t.role.equals(role) & t.active.equals(true),
      orderBy: (t) => t.id.asc(),
      limit: 1,
    );
    return users.isEmpty ? null : users.first;
  }

  static Future<String> demoLogin(Session session, String roleTokenName) async {
    final user = await _userForRole(session, roleTokenName);
    if (user == null) {
      throw ApiException(code: 'NO_DEMO_USER', message: 'No seeded demo user for role $roleTokenName');
    }
    final token = hexOf(randomBytes(32));
    final tokenHash = sha256HexOfString(token);
    final expiresAt = DateTime.now().toUtc().add(const Duration(days: 7));
    await AuthSession.db.insertRow(
      session,
      AuthSession(tokenHash: tokenHash, userId: user.id!, expiresAt: expiresAt),
    );
    return token;
  }

  /// Returns the authenticated context or throws an exception on failure.
  /// All endpoints enforce RBAC server-side through this method.
  static Future<AuthContext> require(
    Session session,
    String token, {
    Set<String> allowedRoles = const {'operator', 'manager', 'auditor'},
  }) async {
    if (token.trim().isEmpty) {
      throw ApiException(code: 'UNAUTHENTICATED', message: 'Missing demo session token. Sign in again.');
    }
    final hash = sha256HexOfString(token.trim());
    final s = await AuthSession.db.findFirstRow(
      session,
      where: (t) => t.tokenHash.equals(hash),
    );
    if (s == null) {
      throw ApiException(code: 'UNAUTHENTICATED', message: 'Invalid demo session token. Sign in again.');
    }
    if (s.expiresAt.isBefore(DateTime.now().toUtc())) {
      throw ApiException(code: 'UNAUTHENTICATED', message: 'Demo session expired. Sign in again.');
    }
    final user = await AppUser.db.findById(session, s.userId);
    if (user == null || !user.active) {
      throw ApiException(code: 'UNAUTHENTICATED', message: 'Demo user missing or inactive.');
    }
    final role = roleToken(user.role);
    if (!allowedRoles.contains(role)) {
      throw ApiException(
          code: 'FORBIDDEN',
          message:
              'Role $role is not allowed to perform this action (allowed: ${allowedRoles.join(', ')}).');
    }
    return AuthContext(user: user, role: role, token: token.trim());
  }

  static Future<bool> logout(Session session, String token) async {
    final hash = sha256HexOfString(token.trim());
    final deleted = await AuthSession.db.deleteWhere(
      session,
      where: (t) => t.tokenHash.equals(hash),
    );
    return deleted.isNotEmpty;
  }

  static String loginPayload(String token, AppUser user, DateTime expiresAt) =>
      jsonEncode({
        'token': token,
        'user': userMap(user),
        'expires_at': expiresAt.toUtc().toIso8601String(),
      });
}
