import 'dart:convert';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../ai/semantic_guard.dart';
import '../generated/protocol.dart';
import '../services/auth_service.dart';
import '../services/ledger_service.dart';
import '../services/seed_service.dart';
import '../services/serialization.dart';
import '../services/workspace_service.dart';

/// Product authentication bridge.
///
/// Passwords and email verification are handled by Serverpod's email IDP
/// endpoints. Once a Serverpod auth session exists, these endpoints create or
/// resolve the app user, workspace membership, and app-layer session token.
class AppAuthEndpoint extends Endpoint {
  Future<Map<String, dynamic>> _profile(
    Session session,
    UuidValue authUserId,
  ) async {
    final profile = await const UserProfiles().findUserProfileByUserId(
      session,
      authUserId,
    );
    return {
      'email': profile.email?.toLowerCase().trim(),
      'full_name': profile.fullName,
    };
  }

  Future<AppUser?> _userForAuth(Session session, UuidValue authUserId) async {
    final linked = await AppUser.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(authUserId.toString()),
    );
    if (linked != null) return linked;
    final profile = await _profile(session, authUserId);
    final email = profile['email']?.toString();
    if (email == null || email.isEmpty) return null;
    final existing = await AppUser.db.findFirstRow(
      session,
      where: (t) => t.email.equals(email),
    );
    if (existing != null && existing.authUserId == null) {
      return AppUser.db.updateRow(
        session,
        existing..authUserId = authUserId.toString(),
      );
    }
    return null;
  }

  Future<String> _sessionPayload(
    Session session,
    AppUser user,
    int workspaceId,
    String token,
  ) async {
    final member = await WorkspaceService.requireMember(
      session,
      userId: user.id!,
      workspaceId: workspaceId,
    );
    final workspace = await Workspace.db.findById(session, workspaceId);
    final workspaces = await WorkspaceService.workspacesForUser(
      session,
      user.id!,
    );
    return jsonEncode({
      'token': token,
      'user': userMap(user),
      'role': roleToken(member.role),
      'workspace': workspace == null
          ? null
          : WorkspaceService.workspaceMap(workspace),
      'workspaces': workspaces,
      'expires_at': DateTime.now()
          .toUtc()
          .add(const Duration(days: 7))
          .toIso8601String(),
    });
  }

  /// Called after Serverpod email-IdP login. Requires a valid Serverpod auth
  /// session (the client sends the auth header automatically).
  Future<String> bootstrap(Session session, {int? preferredWorkspaceId}) async {
    final auth = session.authenticated;
    if (auth == null) {
      throw ApiException(
        code: 'UNAUTHENTICATED',
        message: 'Serverpod email session is missing. Sign in again.',
      );
    }
    await SeedService.ensureSeeded(session);
    final user = await _userForAuth(session, auth.authUserId);
    if (user == null) {
      final profile = await _profile(session, auth.authUserId);
      return jsonEncode({
        'needs_signup': true,
        'email': profile['email'],
        'full_name': profile['full_name'],
      });
    }
    if (!user.active) {
      throw ApiException(
        code: 'ACCOUNT_DISABLED',
        message: 'This account is disabled.',
      );
    }
    final memberships = await WorkspaceService.membershipsForUser(
      session,
      user.id!,
    );
    if (memberships.isEmpty) {
      return jsonEncode({
        'needs_signup': true,
        'email': user.email,
        'full_name': user.displayName,
      });
    }
    WorkspaceMember? active;
    for (final m in memberships) {
      if (m.workspaceId == preferredWorkspaceId) {
        active = m;
        break;
      }
    }
    active ??= memberships.first;
    final token = await AuthService.issueSession(
      session,
      userId: user.id!,
      workspaceId: active.workspaceId,
    );
    return _sessionPayload(session, user, active.workspaceId, token);
  }

  /// Completes the app-side signup after Serverpod email verification and
  /// password creation. Creates a workspace as Manager or redeems an invite.
  Future<String> completeSignup(
    Session session,
    String fullName,
    String? workspaceName,
    String? inviteCode,
  ) async {
    final auth = session.authenticated;
    if (auth == null) {
      throw ApiException(
        code: 'UNAUTHENTICATED',
        message: 'Verify your email before completing sign-up.',
      );
    }
    await SeedService.ensureSeeded(session);
    final profile = await _profile(session, auth.authUserId);
    final email = profile['email']?.toString();
    if (email == null || email.isEmpty) {
      throw ApiException(
        code: 'INVALID_ACCOUNT',
        message: 'Email verification is incomplete.',
      );
    }
    var user = await _userForAuth(session, auth.authUserId);
    if (user != null && !user.active) {
      throw ApiException(
        code: 'ACCOUNT_DISABLED',
        message: 'This account is disabled.',
      );
    }
    final cleanName = fullName.trim().isEmpty
        ? (profile['full_name']?.toString() ?? email.split('@').first)
        : fullName.trim();
    if (user == null) {
      user = await AppUser.db.insertRow(
        session,
        AppUser(
          email: email,
          displayName: cleanName,
          authUserId: auth.authUserId.toString(),
          role: AppRole.apOperator,
          active: true,
        ),
      );
      try {
        await const UserProfiles().changeFullName(
          session,
          auth.authUserId,
          cleanName,
        );
      } catch (_) {}
    } else if (user.authUserId == null) {
      user = await AppUser.db.updateRow(
        session,
        user
          ..authUserId = auth.authUserId.toString()
          ..displayName = cleanName,
      );
    }

    final existingMemberships = await WorkspaceService.membershipsForUser(
      session,
      user.id!,
    );
    WorkspaceMember member;
    if (existingMemberships.isNotEmpty) {
      member = existingMemberships.first;
    } else if (inviteCode != null && inviteCode.trim().isNotEmpty) {
      member = await WorkspaceService.redeemInvite(
        session,
        rawCode: inviteCode,
        userId: user.id!,
      );
    } else {
      final name = (workspaceName ?? '').trim();
      if (name.length < 2) {
        throw ApiException(
          code: 'WORKSPACE_REQUIRED',
          message: 'Enter a workspace name or an invite code.',
        );
      }
      final workspace = await WorkspaceService.createWorkspace(session, name);
      member = await WorkspaceService.ensureMembership(
        session,
        userId: user.id!,
        workspaceId: workspace.id!,
        role: AppRole.financeManager,
      );
    }
    if (user.role != member.role) {
      user = await AppUser.db.updateRow(
        session,
        user..role = member.role,
      );
    }
    final token = await AuthService.issueSession(
      session,
      userId: user.id!,
      workspaceId: member.workspaceId,
    );
    return _sessionPayload(session, user, member.workspaceId, token);
  }

  Future<String> logout(Session session, String token) async {
    final ok = await AuthService.logout(session, token);
    return jsonEncode({'ok': ok});
  }

  Future<String> me(Session session, String token) async {
    final ctx = await AuthService.require(session, token);
    final workspaces = await WorkspaceService.workspacesForUser(
      session,
      ctx.user.id!,
    );
    return jsonEncode({
      'user': userMap(ctx.user),
      'role': ctx.role,
      'workspace_id': ctx.workspaceId,
      'workspaces': workspaces,
    });
  }

  Future<String> workspaces(Session session, String token) async {
    final ctx = await AuthService.require(session, token);
    return jsonEncode({
      'active_workspace_id': ctx.workspaceId,
      'workspaces': await WorkspaceService.workspacesForUser(
        session,
        ctx.user.id!,
      ),
    });
  }

  Future<String> switchWorkspace(
    Session session,
    String token,
    int workspaceId,
  ) async {
    final ctx = await AuthService.require(session, token);
    final newToken = await AuthService.switchWorkspace(
      session,
      token,
      workspaceId,
    );
    return _sessionPayload(session, ctx.user, workspaceId, newToken);
  }

  Future<String> renameWorkspace(
    Session session,
    String token,
    String name,
  ) async {
    final ctx = await AuthService.require(
      session,
      token,
      allowedRoles: const {'manager'},
    );
    await WorkspaceService.renameWorkspace(session, ctx.workspaceId, name);
    return jsonEncode({'workspace_id': ctx.workspaceId, 'name': name.trim()});
  }

  Future<String> listMembers(Session session, String token) async {
    final ctx = await AuthService.require(
      session,
      token,
      allowedRoles: const {'manager'},
    );
    return jsonEncode(
      await WorkspaceService.listMembers(session, ctx.workspaceId),
    );
  }

  Future<String> updateMemberRole(
    Session session,
    String token,
    int memberId,
    String role,
  ) async {
    final ctx = await AuthService.require(
      session,
      token,
      allowedRoles: const {'manager'},
    );
    await WorkspaceService.updateMemberRole(
      session,
      workspaceId: ctx.workspaceId,
      memberId: memberId,
      role: roleFromToken(role),
    );
    return jsonEncode({'ok': true});
  }

  Future<String> removeMember(
    Session session,
    String token,
    int memberId,
  ) async {
    final ctx = await AuthService.require(
      session,
      token,
      allowedRoles: const {'manager'},
    );
    await WorkspaceService.removeMember(
      session,
      workspaceId: ctx.workspaceId,
      memberId: memberId,
    );
    return jsonEncode({'ok': true});
  }

  Future<String> leaveWorkspace(Session session, String token) async {
    final ctx = await AuthService.require(session, token);
    await WorkspaceService.leaveWorkspace(
      session,
      workspaceId: ctx.workspaceId,
      userId: ctx.user.id!,
    );
    return jsonEncode({'ok': true});
  }

  Future<String> createInvite(
    Session session,
    String token,
    String role,
  ) async {
    final ctx = await AuthService.require(
      session,
      token,
      allowedRoles: const {'manager'},
    );
    final appRole = roleFromToken(role);
    final result = await WorkspaceService.createInvite(
      session,
      workspaceId: ctx.workspaceId,
      createdByUserId: ctx.user.id!,
      role: appRole,
    );
    return jsonEncode({
      ...WorkspaceService.inviteMap(result.invite),
      'code': result.code,
    });
  }

  Future<String> listInvites(Session session, String token) async {
    final ctx = await AuthService.require(
      session,
      token,
      allowedRoles: const {'manager'},
    );
    return jsonEncode(
      await WorkspaceService.listInvites(session, ctx.workspaceId),
    );
  }

  Future<String> revokeInvite(
    Session session,
    String token,
    int inviteId,
  ) async {
    final ctx = await AuthService.require(
      session,
      token,
      allowedRoles: const {'manager'},
    );
    await WorkspaceService.revokeInvite(session, ctx.workspaceId, inviteId);
    return jsonEncode({'ok': true});
  }

  Future<String> redeemInvite(
    Session session,
    String token,
    String code,
  ) async {
    final ctx = await AuthService.require(session, token);
    final member = await WorkspaceService.redeemInvite(
      session,
      rawCode: code,
      userId: ctx.user.id!,
    );
    final newToken = await AuthService.switchWorkspace(
      session,
      token,
      member.workspaceId,
    );
    return _sessionPayload(session, ctx.user, member.workspaceId, newToken);
  }

  /// Lightweight health/attestation honesty check (does not require auth).
  Future<String> health(Session session) async {
    final head = await LedgerService.ledgerHead(session, 1);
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
