import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/crypto_primitives.dart';
import 'serialization.dart';

class WorkspaceService {
  static const demoWorkspaceName = 'Meridian Components';

  static Map<String, dynamic> workspaceMap(Workspace w) => {
        'id': w.id,
        'name': w.name,
        'created_at': iso(w.createdAt),
      };

  static Map<String, dynamic> memberMap(
    WorkspaceMember m, {
    AppUser? user,
  }) =>
      {
        'id': m.id,
        'workspace_id': m.workspaceId,
        'user_id': m.userId,
        'role': roleToken(m.role),
        'email': user?.email,
        'display_name': user?.displayName,
        'created_at': iso(m.createdAt),
      };

  static Map<String, dynamic> inviteMap(WorkspaceInvite i) => {
        'id': i.id,
        'workspace_id': i.workspaceId,
        'role': roleToken(i.role),
        'created_at': iso(i.createdAt),
        'expires_at': iso(i.expiresAt),
        'used_at': iso(i.usedAt),
        'revoked_at': iso(i.revokedAt),
      };

  static Future<Workspace> ensureDemoWorkspace(Session session) async {
    var workspace = await Workspace.db.findFirstRow(
      session,
      where: (t) => t.name.equals(demoWorkspaceName),
      orderBy: (t) => t.id.asc(),
    );
    if (workspace != null) return workspace;
    workspace = await Workspace.db.insertRow(
      session,
      Workspace(name: demoWorkspaceName),
    );
    await seedDefaultRules(session, workspace.id!);
    return workspace;
  }

  static Future<Workspace> createWorkspace(Session session, String name) async {
    final clean = name.trim();
    if (clean.length < 2 || clean.length > 64) {
      throw ApiException(
        code: 'INVALID_WORKSPACE_NAME',
        message: 'Workspace name must be between 2 and 64 characters.',
      );
    }
    final workspace = await Workspace.db.insertRow(
      session,
      Workspace(name: clean),
    );
    await seedDefaultRules(session, workspace.id!);
    return workspace;
  }

  static Future<void> seedDefaultRules(Session session, int workspaceId) async {
    final count = await ApprovalRule.db.count(
      session,
      where: (t) => t.workspaceId.equals(workspaceId),
    );
    if (count > 0) return;
    final rules = [
      ('auto-approve', 'auto_approve', 0, 49999, 'auto', 0),
      ('manager', 'manager', 50000, 499999, 'manager', 1),
      ('admin', 'admin', 500000, 999999, 'admin', 2),
      ('dual', 'dual', 1000000, null, 'dual', 3),
    ];
    for (final r in rules) {
      await ApprovalRule.db.insertRow(
        session,
        ApprovalRule(
          workspaceId: workspaceId,
          name: r.$1,
          ruleToken: r.$2,
          minAmountCents: r.$3,
          maxAmountCents: r.$4,
          approverRole: r.$5,
          priority: r.$6,
          active: true,
        ),
      );
    }
  }

  static Future<WorkspaceMember?> membership(
    Session session,
    int userId,
    int workspaceId,
  ) =>
      WorkspaceMember.db.findFirstRow(
        session,
        where: (t) =>
            t.userId.equals(userId) & t.workspaceId.equals(workspaceId),
      );

  static Future<WorkspaceMember> ensureMembership(
    Session session, {
    required int userId,
    required int workspaceId,
    required AppRole role,
    bool updateRole = false,
  }) async {
    var member = await membership(session, userId, workspaceId);
    if (member == null) {
      member = await WorkspaceMember.db.insertRow(
        session,
        WorkspaceMember(
          workspaceId: workspaceId,
          userId: userId,
          role: role,
        ),
      );
      return member;
    }
    if (updateRole && member.role != role) {
      member = await WorkspaceMember.db.updateRow(
        session,
        member..role = role,
      );
    }
    return member;
  }

  static Future<List<WorkspaceMember>> membershipsForUser(
    Session session,
    int userId,
  ) =>
      WorkspaceMember.db.find(
        session,
        where: (t) => t.userId.equals(userId),
        orderBy: (t) => t.id.asc(),
      );

  static Future<List<Map<String, dynamic>>> workspacesForUser(
    Session session,
    int userId,
  ) async {
    final memberships = await membershipsForUser(session, userId);
    final out = <Map<String, dynamic>>[];
    for (final m in memberships) {
      final w = await Workspace.db.findById(session, m.workspaceId);
      if (w == null) continue;
      out.add({
        ...workspaceMap(w),
        'role': roleToken(m.role),
        'membership_id': m.id,
      });
    }
    return out;
  }

  static Future<WorkspaceMember> requireMember(
    Session session, {
    required int userId,
    required int workspaceId,
    Set<String> allowedRoles = const {'operator', 'manager', 'auditor'},
  }) async {
    final member = await membership(session, userId, workspaceId);
    if (member == null) {
      throw ApiException(
        code: 'FORBIDDEN',
        message: 'You are not a member of this workspace.',
      );
    }
    final role = roleToken(member.role);
    if (!allowedRoles.contains(role)) {
      throw ApiException(
        code: 'FORBIDDEN',
        message: 'Role $role is not allowed to perform this action.',
      );
    }
    return member;
  }

  static Future<({WorkspaceInvite invite, String code})> createInvite(
    Session session, {
    required int workspaceId,
    required int createdByUserId,
    required AppRole role,
    int expiryDays = 7,
  }) async {
    final raw = base64Url
        .encode(randomBytes(18))
        .replaceAll('=', '')
        .toLowerCase();
    final now = DateTime.now().toUtc();
    final invite = await WorkspaceInvite.db.insertRow(
      session,
      WorkspaceInvite(
        workspaceId: workspaceId,
        codeHash: sha256HexOfString(raw),
        role: role,
        createdByUserId: createdByUserId,
        createdAt: now,
        expiresAt: now.add(Duration(days: expiryDays)),
      ),
    );
    // The raw code is returned only once and never stored in plaintext.
    return (invite: invite, code: raw);
  }


  static Future<WorkspaceInvite?> validateInvite(
    Session session,
    String rawCode,
  ) async {
    final code = rawCode.trim().toLowerCase();
    if (code.isEmpty) return null;
    final invite = await WorkspaceInvite.db.findFirstRow(
      session,
      where: (t) => t.codeHash.equals(sha256HexOfString(code)),
    );
    if (invite == null) return null;
    final now = DateTime.now().toUtc();
    if (invite.usedAt != null ||
        invite.revokedAt != null ||
        invite.expiresAt.isBefore(now)) {
      return null;
    }
    return invite;
  }

  static Future<WorkspaceMember> redeemInvite(
    Session session, {
    required String rawCode,
    required int userId,
  }) async {
    final invite = await validateInvite(session, rawCode);
    if (invite == null) {
      throw ApiException(
        code: 'INVALID_INVITE',
        message: 'This invite code is invalid, expired, revoked, or already used.',
      );
    }
    final existing = await membership(session, userId, invite.workspaceId);
    if (existing != null) {
      throw ApiException(
        code: 'ALREADY_MEMBER',
        message: 'You are already a member of this workspace.',
      );
    }
    final now = DateTime.now().toUtc();
    await WorkspaceInvite.db.updateRow(
      session,
      invite
        ..usedAt = now
        ..usedByUserId = userId,
    );
    return WorkspaceMember.db.insertRow(
      session,
      WorkspaceMember(
        workspaceId: invite.workspaceId,
        userId: userId,
        role: invite.role,
        createdAt: now,
      ),
    );
  }

  static Future<List<Map<String, dynamic>>> listMembers(
    Session session,
    int workspaceId,
  ) async {
    final rows = await WorkspaceMember.db.find(
      session,
      where: (t) => t.workspaceId.equals(workspaceId),
      orderBy: (t) => t.id.asc(),
    );
    final out = <Map<String, dynamic>>[];
    for (final m in rows) {
      final user = await AppUser.db.findById(session, m.userId);
      out.add(memberMap(m, user: user));
    }
    return out;
  }

  static Future<List<Map<String, dynamic>>> listInvites(
    Session session,
    int workspaceId,
  ) async {
    final rows = await WorkspaceInvite.db.find(
      session,
      where: (t) => t.workspaceId.equals(workspaceId),
      orderBy: (t) => t.id.desc(),
    );
    return rows.map(inviteMap).toList();
  }

  static Future<void> revokeInvite(
    Session session,
    int workspaceId,
    int inviteId,
  ) async {
    final invite = await WorkspaceInvite.db.findFirstRow(
      session,
      where: (t) => t.id.equals(inviteId) & t.workspaceId.equals(workspaceId),
    );
    if (invite == null) {
      throw ApiException(code: 'NOT_FOUND', message: 'Invite not found.');
    }
    if (invite.usedAt != null || invite.revokedAt != null) return;
    await WorkspaceInvite.db.updateRow(
      session,
      invite..revokedAt = DateTime.now().toUtc(),
    );
  }

  static Future<void> renameWorkspace(
    Session session,
    int workspaceId,
    String name,
  ) async {
    final clean = name.trim();
    if (clean.length < 2 || clean.length > 64) {
      throw ApiException(
        code: 'INVALID_WORKSPACE_NAME',
        message: 'Workspace name must be between 2 and 64 characters.',
      );
    }
    final w = await Workspace.db.findById(session, workspaceId);
    if (w == null) throw ApiException(code: 'NOT_FOUND', message: 'Workspace not found.');
    await Workspace.db.updateRow(session, w..name = clean);
  }

  static Future<void> updateMemberRole(
    Session session, {
    required int workspaceId,
    required int memberId,
    required AppRole role,
  }) async {
    final member = await WorkspaceMember.db.findFirstRow(
      session,
      where: (t) => t.id.equals(memberId) & t.workspaceId.equals(workspaceId),
    );
    if (member == null) {
      throw ApiException(code: 'NOT_FOUND', message: 'Member not found.');
    }
    if (member.role == AppRole.financeManager && role != AppRole.financeManager) {
      final managers = await WorkspaceMember.db.count(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) &
            t.role.equals(AppRole.financeManager),
      );
      if (managers <= 1) {
        throw ApiException(
          code: 'LAST_MANAGER',
          message: 'A workspace must keep at least one Manager.',
        );
      }
    }
    await WorkspaceMember.db.updateRow(session, member..role = role);
  }

  static Future<void> removeMember(
    Session session, {
    required int workspaceId,
    required int memberId,
  }) async {
    final member = await WorkspaceMember.db.findFirstRow(
      session,
      where: (t) => t.id.equals(memberId) & t.workspaceId.equals(workspaceId),
    );
    if (member == null) {
      throw ApiException(code: 'NOT_FOUND', message: 'Member not found.');
    }
    if (member.role == AppRole.financeManager) {
      final managers = await WorkspaceMember.db.count(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) &
            t.role.equals(AppRole.financeManager),
      );
      if (managers <= 1) {
        throw ApiException(
          code: 'LAST_MANAGER',
          message: 'A workspace must keep at least one Manager.',
        );
      }
    }
    await WorkspaceMember.db.deleteRow(session, member);
  }

  static Future<void> leaveWorkspace(
    Session session, {
    required int workspaceId,
    required int userId,
  }) async {
    final member = await membership(session, userId, workspaceId);
    if (member == null) {
      throw ApiException(code: 'NOT_FOUND', message: 'Member not found.');
    }
    if (member.role == AppRole.financeManager) {
      final managers = await WorkspaceMember.db.count(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) &
            t.role.equals(AppRole.financeManager),
      );
      if (managers <= 1) {
        throw ApiException(
          code: 'LAST_MANAGER',
          message: 'Promote another Manager before leaving this workspace.',
        );
      }
    }
    await WorkspaceMember.db.deleteRow(session, member);
  }
}
