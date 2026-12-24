import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/crypto_primitives.dart';
import 'serialization.dart';
import 'workspace_service.dart';

class AuthContext {
  final AppUser user;
  final String role;
  final String token;
  final int workspaceId;

  const AuthContext({
    required this.user,
    required this.role,
    required this.token,
    required this.workspaceId,
  });
}

class AuthService {
  /// Issues an app-layer opaque session token bound to a workspace.
  static Future<String> issueSession(
    Session session, {
    required int userId,
    required int workspaceId,
    Duration lifetime = const Duration(days: 7),
  }) async {
    final token = hexOf(randomBytes(32));
    final tokenHash = sha256HexOfString(token);
    final expiresAt = DateTime.now().toUtc().add(lifetime);
    await AuthSession.db.insertRow(
      session,
      AuthSession(
        tokenHash: tokenHash,
        userId: userId,
        workspaceId: workspaceId,
        expiresAt: expiresAt,
      ),
    );
    return token;
  }

  /// Re-issues an existing session in another workspace after verifying
  /// membership.
  static Future<String> switchWorkspace(
    Session session,
    String token,
    int workspaceId,
  ) async {
    final hash = sha256HexOfString(token.trim());
    final row = await AuthSession.db.findFirstRow(
      session,
      where: (t) => t.tokenHash.equals(hash),
    );
    if (row == null) {
      throw ApiException(
        code: 'UNAUTHENTICATED',
        message: 'Invalid session. Sign in again.',
      );
    }
    if (row.expiresAt.isBefore(DateTime.now().toUtc())) {
      throw ApiException(
        code: 'UNAUTHENTICATED',
        message: 'Session expired. Sign in again.',
      );
    }
    await WorkspaceService.requireMember(
      session,
      userId: row.userId,
      workspaceId: workspaceId,
    );
    await AuthSession.db.updateRow(
      session,
      row..workspaceId = workspaceId,
    );
    return token.trim();
  }

  /// Returns the authenticated context or throws an exception on failure.
  /// All endpoints enforce RBAC server-side through this method.
  static Future<AuthContext> require(
    Session session,
    String token, {
    Set<String> allowedRoles = const {'operator', 'manager', 'auditor'},
  }) async {
    if (token.trim().isEmpty) {
      throw ApiException(
        code: 'UNAUTHENTICATED',
        message: 'Missing session token. Sign in again.',
      );
    }
    final hash = sha256HexOfString(token.trim());
    final s = await AuthSession.db.findFirstRow(
      session,
      where: (t) => t.tokenHash.equals(hash),
    );
    if (s == null) {
      throw ApiException(
        code: 'UNAUTHENTICATED',
        message: 'Invalid session token. Sign in again.',
      );
    }
    if (s.expiresAt.isBefore(DateTime.now().toUtc())) {
      throw ApiException(
        code: 'UNAUTHENTICATED',
        message: 'Session expired. Sign in again.',
      );
    }
    if (s.workspaceId == null) {
      throw ApiException(
        code: 'UNAUTHENTICATED',
        message: 'Session has no active workspace. Sign in again.',
      );
    }
    final user = await AppUser.db.findById(session, s.userId);
    if (user == null || !user.active) {
      throw ApiException(
        code: 'UNAUTHENTICATED',
        message: 'Account missing or inactive.',
      );
    }
    final member = await WorkspaceService.requireMember(
      session,
      userId: user.id!,
      workspaceId: s.workspaceId!,
      allowedRoles: allowedRoles,
    );
    return AuthContext(
      user: user,
      role: roleToken(member.role),
      token: token.trim(),
      workspaceId: s.workspaceId!,
    );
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
