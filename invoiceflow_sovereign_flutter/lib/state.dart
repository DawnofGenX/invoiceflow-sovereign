import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:invoiceflow_sovereign_client/invoiceflow_sovereign_client.dart';
import 'package:serverpod_auth_core_flutter/serverpod_auth_core_flutter.dart';
import 'package:web/web.dart' as web;

import 'web_ocr.dart';

const _themeStorageKey = 'invoiceflow_light_mode';
const _workspaceStorageKey = 'invoiceflow_active_workspace_id';

bool _readLightMode() {
  try {
    return web.window.localStorage.getItem(_themeStorageKey) == '1';
  } catch (_) {
    return false;
  }
}

void _writeLightMode(bool light) {
  try {
    web.window.localStorage.setItem(_themeStorageKey, light ? '1' : '0');
  } catch (_) {}
}

int? _readWorkspaceId() {
  try {
    final raw = web.window.localStorage.getItem(_workspaceStorageKey);
    return raw == null ? null : int.tryParse(raw);
  } catch (_) {
    return null;
  }
}

void _writeWorkspaceId(int? id) {
  try {
    if (id == null) {
      web.window.localStorage.removeItem(_workspaceStorageKey);
    } else {
      web.window.localStorage.setItem(_workspaceStorageKey, '$id');
    }
  } catch (_) {}
}

Map<String, dynamic> _asMap(String s) =>
    Map<String, dynamic>.from(jsonDecode(s) as Map);
List<Map<String, dynamic>> _asList(String s) => (jsonDecode(s) as List)
    .map((e) => Map<String, dynamic>.from(e as Map))
    .toList();

Map<String, dynamic> _mapOf(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

List<Map<String, dynamic>> _listOf(Object? v) => v is List
    ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : <Map<String, dynamic>>[];

int? _idOf(Object? v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

String? _stringOf(Object? v) {
  final s = v?.toString();
  return s == null || s.isEmpty ? null : s;
}

class AppState extends ChangeNotifier {
  final Client client;
  AppState(this.client);

  // Session / workspace identity.
  String? token;
  Map<String, dynamic>? user;
  String? role;
  Map<String, dynamic>? workspace;
  List<Map<String, dynamic>> workspaces = [];
  bool _bootStarted = false;
  bool booting = true;
  String? bootError;
  bool needsSignup = false;
  String? signupEmail;
  String? signupFullName;

  // Workspace evidence data.
  List<Map<String, dynamic>> members = [];
  List<Map<String, dynamic>> invites = [];
  Map<String, dynamic> metrics = {};
  List<Map<String, dynamic>> invoices = [];
  List<Map<String, dynamic>> auditEntries = [];
  List<Map<String, dynamic>> vendors = [];
  Map<String, dynamic>? attestation;
  Map<String, dynamic>? keys;

  // UI state.
  bool busy = false;
  bool authBusy = false;
  bool initialized = false;
  bool lightMode = _readLightMode();
  String? error;
  String? authError;

  bool get loggedIn => token != null;
  bool get isManager => role == 'manager';
  bool get isAuditor => role == 'auditor';
  bool get isOperator => role == 'operator';

  String get displayName =>
      _stringOf(user?['display_name']) ?? _stringOf(user?['email']) ?? 'User';

  String get activeWorkspaceName =>
      _stringOf(workspace?['name']) ?? 'Workspace';

  String get activeWorkspaceRole => role ?? '—';

  /// Reads the stored Serverpod auth session on startup and, if present,
  /// exchanges it for the product's workspace-scoped session token.
  Future<void> initialize() async {
    if (_bootStarted) return;
    _bootStarted = true;
    booting = true;
    bootError = null;
    notifyListeners();
    try {
      await client.auth.initialize(timeout: const Duration(seconds: 8));
      if (client.auth.isAuthenticated) {
        await _bootstrapSession();
      }
    } catch (e) {
      bootError = cleanError(e);
    } finally {
      booting = false;
      notifyListeners();
    }
  }

  Future<void> retryBoot() async {
    _bootStarted = false;
    await initialize();
  }

  Future<void> _bootstrapSession({int? preferredWorkspaceId}) async {
    final raw = await client.appAuth.bootstrap(
      preferredWorkspaceId: preferredWorkspaceId ?? _readWorkspaceId(),
    );
    final map = _asMap(raw);
    if (map['needs_signup'] == true) {
      token = null;
      user = null;
      role = null;
      workspace = null;
      workspaces = [];
      needsSignup = true;
      signupEmail = _stringOf(map['email']);
      signupFullName = _stringOf(map['full_name']);
      initialized = false;
      _clearWorkspaceData();
      notifyListeners();
      return;
    }
    await _applySession(map);
  }

  Future<void> _applySession(Map<String, dynamic> map) async {
    final newToken = _stringOf(map['token']);
    if (newToken == null) {
      throw Exception('The server did not return a session token.');
    }
    token = newToken;
    user = _mapOf(map['user']);
    role = _stringOf(map['role']);
    workspace = map['workspace'] == null ? null : _mapOf(map['workspace']);
    workspaces = _listOf(map['workspaces']);
    needsSignup = false;
    signupEmail = null;
    signupFullName = null;
    bootError = null;
    error = null;
    _writeWorkspaceId(
      _idOf(workspace?['id']) ?? _idOf(workspaces.firstOrNull?['id']),
    );
    await _loadAll();
    initialized = true;
    notifyListeners();
  }

  void _clearWorkspaceData() {
    metrics = {};
    invoices = [];
    vendors = [];
    auditEntries = [];
    attestation = null;
    keys = null;
    members = [];
    invites = [];
  }

  void _clearSession() {
    token = null;
    user = null;
    role = null;
    workspace = null;
    workspaces = [];
    initialized = false;
    needsSignup = false;
    signupEmail = null;
    signupFullName = null;
    _clearWorkspaceData();
    error = null;
    authError = null;
    bootError = null;
  }

  /// Human-readable error mapping for API, auth-IDP and transport failures.
  String cleanError(Object e) {
    if (e is ApiException) {
      final message = e.message.trim();
      return message.isEmpty ? e.code : '$message (${e.code})';
    }
    final s = e.toString();
    if (s.contains('EmailAccountLoginException')) {
      if (s.contains('invalidCredentials')) return 'Invalid email or password.';
      if (s.contains('tooManyAttempts')) {
        return 'Too many sign-in attempts. Wait a few minutes and try again.';
      }
      return 'Sign-in failed. Please try again.';
    }
    if (s.contains('EmailAccountRequestException')) {
      if (s.contains('policyViolation')) {
        return 'That password does not meet the password policy.';
      }
      if (s.contains('expired')) {
        return 'The verification code has expired. Request a new code.';
      }
      if (s.contains('invalid')) {
        return 'Invalid verification code. Check the code and try again.';
      }
      if (s.contains('tooManyAttempts')) {
        return 'Too many attempts. Wait a few minutes and try again.';
      }
      return 'We could not complete that request. Please try again.';
    }
    if (s.contains('EmailAccountPasswordResetException')) {
      if (s.contains('policyViolation')) {
        return 'That password does not meet the password policy.';
      }
      if (s.contains('expired')) {
        return 'The reset code has expired. Request a new code.';
      }
      if (s.contains('invalid')) {
        return 'Invalid reset code. Check the code and try again.';
      }
      if (s.contains('tooManyAttempts')) {
        return 'Too many reset attempts. Wait a few minutes and try again.';
      }
      return 'Password reset failed. Please try again.';
    }
    if (s.contains('AuthUserBlockedException')) {
      return 'This account has been blocked. Contact a workspace Manager.';
    }
    if (s.contains('ServerpodClientNetworkException') ||
        s.contains('Failed host lookup') ||
        s.contains('SocketException') ||
        s.contains('ClientException')) {
      return 'Cannot reach the server. Check your connection and try again.';
    }
    if (s.contains('TimeoutException')) {
      return 'The server took too long to respond. Try again.';
    }
    final api = RegExp(
      r'ApiException\(code: ([^,]+), message: (.*)\)',
    ).firstMatch(s);
    if (api != null) return '${api.group(2)} (${api.group(1)})';
    final i = s.indexOf('Exception: ');
    return i >= 0 ? s.substring(i + 11).split('\n').first : s.split('\n').first;
  }

  Future<T?> _authAction<T>(Future<T> Function() fn) async {
    if (authBusy) return null;
    authBusy = true;
    authError = null;
    notifyListeners();
    try {
      return await fn();
    } catch (e) {
      authError = cleanError(e);
      return null;
    } finally {
      authBusy = false;
      notifyListeners();
    }
  }

  Future<T?> _runValue<T>(Future<T> Function() fn) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      return await fn();
    } catch (e) {
      error = cleanError(e);
      return null;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  void clearAuthError() {
    if (authError == null) return;
    authError = null;
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Authentication
  // -------------------------------------------------------------------------

  Future<bool> login(String email, String password) async {
    final ok = await _authAction<bool>(() async {
      final auth = await client.emailIdp.login(
        email: email.trim(),
        password: password,
      );
      await client.auth.updateSignedInUser(auth);
      final raw = await client.appAuth.bootstrap(
        preferredWorkspaceId: _readWorkspaceId(),
      );
      final map = _asMap(raw);
      if (map['needs_signup'] == true) {
        token = null;
        user = null;
        role = null;
        workspace = null;
        workspaces = [];
        needsSignup = true;
        signupEmail = _stringOf(map['email']) ?? email.trim();
        signupFullName = _stringOf(map['full_name']);
        initialized = false;
        _clearWorkspaceData();
        notifyListeners();
        return true;
      }
      await _applySession(map);
      return true;
    });
    return ok == true;
  }

  Future<UuidValue?> startRegistration(String email) async {
    final cleanEmail = email.trim();
    signupEmail = cleanEmail;
    return _authAction<UuidValue>(
      () => client.emailIdp.startRegistration(email: cleanEmail),
    );
  }

  Future<String?> verifyRegistrationCode(
    UuidValue accountRequestId,
    String verificationCode,
  ) => _authAction<String>(
    () => client.emailIdp.verifyRegistrationCode(
      accountRequestId: accountRequestId,
      verificationCode: verificationCode.trim(),
    ),
  );

  /// Completes Serverpod email registration and the product sign-up
  /// (workspace creation or invite redemption) in one action.
  Future<bool> finishRegistration({
    required String fullName,
    required String registrationToken,
    required String password,
    String? workspaceName,
    String? inviteCode,
  }) async {
    final ok = await _authAction<bool>(() async {
      final auth = await client.emailIdp.finishRegistration(
        registrationToken: registrationToken,
        password: password,
      );
      await client.auth.updateSignedInUser(auth);
      try {
        final raw = await client.appAuth.completeSignup(
          fullName.trim(),
          workspaceName?.trim().isEmpty == true ? null : workspaceName?.trim(),
          inviteCode?.trim().isEmpty == true ? null : inviteCode?.trim(),
        );
        await _applySession(_asMap(raw));
        return true;
      } catch (_) {
        // The email account now exists; keep the auth session so the user can
        // retry workspace setup without repeating email verification.
        needsSignup = true;
        signupFullName = fullName.trim();
        token = null;
        user = null;
        role = null;
        workspace = null;
        workspaces = [];
        initialized = false;
        _clearWorkspaceData();
        notifyListeners();
        rethrow;
      }
    });
    return ok == true;
  }

  /// Completes workspace setup for an already-authenticated email account
  /// that has no workspace membership yet.
  Future<bool> completePendingSignup({
    required String fullName,
    String? workspaceName,
    String? inviteCode,
  }) async {
    final ok = await _authAction<bool>(() async {
      final raw = await client.appAuth.completeSignup(
        fullName.trim(),
        workspaceName?.trim().isEmpty == true ? null : workspaceName?.trim(),
        inviteCode?.trim().isEmpty == true ? null : inviteCode?.trim(),
      );
      await _applySession(_asMap(raw));
      return true;
    });
    return ok == true;
  }

  Future<UuidValue?> startPasswordReset(String email) => _authAction<UuidValue>(
    () => client.emailIdp.startPasswordReset(email: email.trim()),
  );

  Future<String?> verifyPasswordResetCode(
    UuidValue passwordResetRequestId,
    String verificationCode,
  ) => _authAction<String>(
    () => client.emailIdp.verifyPasswordResetCode(
      passwordResetRequestId: passwordResetRequestId,
      verificationCode: verificationCode.trim(),
    ),
  );

  Future<bool> finishPasswordReset(
    String finishPasswordResetToken,
    String newPassword,
  ) async {
    final ok = await _authAction<bool>(() async {
      await client.emailIdp.finishPasswordReset(
        finishPasswordResetToken: finishPasswordResetToken,
        newPassword: newPassword,
      );
      return true;
    });
    return ok == true;
  }

  Future<void> logout() async {
    final t = token;
    final hadAuth = client.auth.isAuthenticated;
    _clearSession();
    initialized = false;
    notifyListeners();
    if (t != null) {
      try {
        await client.appAuth.logout(t);
      } catch (_) {}
    }
    if (hadAuth) {
      try {
        await client.auth.signOutDevice();
      } catch (_) {}
    }
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Workspace data
  // -------------------------------------------------------------------------

  Future<void> _loadAll() async {
    final t = token!;
    final calls = <Future<String>>[
      client.audit.metrics(t),
      client.invoice.listInvoices(t),
      client.invoice.listVendors(t),
      client.attestation.getAttestation(t),
      client.export.getPublicKeys(t),
      client.audit.listEntries(t),
    ];
    final manager = isManager;
    if (manager) {
      calls.add(client.appAuth.listMembers(t));
      calls.add(client.appAuth.listInvites(t));
    }
    final results = await Future.wait<String>(calls);
    metrics = _asMap(results[0]);
    invoices = _asList(results[1]);
    vendors = _asList(results[2]);
    attestation = _asMap(results[3]);
    keys = _asMap(results[4]);
    auditEntries = _asList(results[5]);
    if (manager) {
      members = _asList(results[6]);
      invites = _asList(results[7]);
    } else {
      members = [];
      invites = [];
    }
  }

  Future<void> refreshAll() async {
    if (token == null) return;
    await _runValue<void>(() async {
      await _loadAll();
      initialized = true;
    });
  }

  Future<Map<String, dynamic>> detail(int id) async {
    final t = token!;
    return _asMap(await client.invoice.getInvoice(t, id));
  }

  Future<bool> approve(int id) async {
    final ok = await _runValue<bool>(() async {
      await client.invoice.approve(token!, id);
      await _loadAll();
      return true;
    });
    return ok == true;
  }

  Future<bool> reject(int id, String reason) async {
    final ok = await _runValue<bool>(() async {
      await client.invoice.reject(token!, id, reason);
      await _loadAll();
      return true;
    });
    return ok == true;
  }

  Future<bool> hold(int id, String reason) async {
    final ok = await _runValue<bool>(() async {
      await client.invoice.hold(token!, id, reason);
      await _loadAll();
      return true;
    });
    return ok == true;
  }

  Future<bool> waive(int id, String reason) async {
    final ok = await _runValue<bool>(() async {
      await client.invoice.waive(token!, id, reason);
      await _loadAll();
      return true;
    });
    return ok == true;
  }

  Future<bool> verifyBaseline(int vendorId) async {
    final ok = await _runValue<bool>(() async {
      await client.invoice.verifyBankBaseline(token!, vendorId);
      await _loadAll();
      return true;
    });
    return ok == true;
  }

  Future<Map<String, dynamic>?> verifyLedger() =>
      _runValue<Map<String, dynamic>>(
        () async => _asMap(await client.audit.verifyLedger(token!)),
      );

  Future<Map<String, dynamic>?> exportInvoice(int id) =>
      _runValue<Map<String, dynamic>>(
        () async => _asMap(await client.export.exportInvoiceBundle(token!, id)),
      );

  Future<Map<String, dynamic>?> exportRegister() =>
      _runValue<Map<String, dynamic>>(
        () async => _asMap(await client.export.exportRegisterBundle(token!)),
      );

  Future<Map<String, dynamic>?> verifyBundle(String bundleJson) =>
      _runValue<Map<String, dynamic>>(
        () async =>
            _asMap(await client.export.verifyBundle(token!, bundleJson)),
      );

  Stream<AuditEntry> auditStream(int invoiceId) =>
      client.audit.auditStream(token!, invoiceId: invoiceId);

  // -------------------------------------------------------------------------
  // Uploads
  // -------------------------------------------------------------------------

  Future<Map<String, dynamic>?> uploadDocument({
    required String fileName,
    required Uint8List bytes,
  }) => _runValue<Map<String, dynamic>>(() async {
    final lower = fileName.toLowerCase();
    Map<String, dynamic> detail;
    if (lower.endsWith('.json') || lower.endsWith('.txt')) {
      final b64 = base64.encode(bytes);
      detail = _asMap(
        await client.invoice.uploadInvoice(token!, fileName, b64),
      );
    } else if (lower.endsWith('.pdf') ||
        lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg')) {
      var text = '';
      String? layoutJson;
      String? diagnostics;
      try {
        final extracted = await extractDocumentWithLayout(bytes, fileName);
        text = extracted.text;
        layoutJson = extracted.layoutJson;
        if (extracted.layoutOmittedForSize) {
          diagnostics = 'layout_omitted_size_limit';
        }
      } catch (e) {
        diagnostics = 'Local browser OCR failed: $e';
      }
      if (text.trim().isEmpty) {
        final emptyMsg =
            'Local browser OCR found no readable text in the document.';
        diagnostics = diagnostics == null ? emptyMsg : '$diagnostics; $emptyMsg';
      }
      detail = _asMap(
        await client.invoice.uploadOcrText(
          token!,
          fileName,
          text,
          ocrDiagnostics: diagnostics,
          ocrLayoutJson: layoutJson,
        ),
      );
    } else {
      throw Exception(
        'Unsupported file type. Upload a PDF, PNG/JPG image, JSON, or plain-text document.',
      );
    }
    await _loadAll();
    return detail;
  });

  /// Paste-text fallback for structured JSON or plain text.
  Future<Map<String, dynamic>?> uploadText(
    String fileName,
    String content,
  ) => _runValue<Map<String, dynamic>>(() async {
    final name = fileName.trim().isEmpty
        ? 'pasted_invoice.txt'
        : fileName.trim();
    final b64 = base64.encode(utf8.encode(content));
    final detail = _asMap(
      await client.invoice.uploadInvoice(token!, name, b64),
    );
    await _loadAll();
    return detail;
  });

  // -------------------------------------------------------------------------
  // Workspaces, members, invites
  // -------------------------------------------------------------------------

  Future<bool> switchWorkspace(int workspaceId) async {
    if (workspaceId == _idOf(workspace?['id'])) return true;
    final ok = await _runValue<bool>(() async {
      final raw = await client.appAuth.switchWorkspace(token!, workspaceId);
      await _applySession(_asMap(raw));
      return true;
    });
    return ok == true;
  }

  Future<bool> redeemInvite(String code) async {
    final clean = code.trim();
    if (clean.isEmpty) return false;
    final ok = await _runValue<bool>(() async {
      final raw = await client.appAuth.redeemInvite(token!, clean);
      await _applySession(_asMap(raw));
      return true;
    });
    return ok == true;
  }

  Future<bool> renameWorkspace(String name) async {
    final clean = name.trim();
    final ok = await _runValue<bool>(() async {
      final raw = await client.appAuth.renameWorkspace(token!, clean);
      final map = _asMap(raw);
      final updatedName = _stringOf(map['name']) ?? clean;
      final wid = _idOf(map['workspace_id']) ?? _idOf(workspace?['id']);
      if (workspace != null) {
        workspace = {...workspace!, 'name': updatedName};
      }
      workspaces = workspaces
          .map((w) => _idOf(w['id']) == wid ? {...w, 'name': updatedName} : w)
          .toList();
      return true;
    });
    return ok == true;
  }

  Future<void> _refreshSessionMeta() async {
    final raw = await client.appAuth.me(token!);
    final map = _asMap(raw);
    user = _mapOf(map['user']);
    role = _stringOf(map['role']);
    workspaces = _listOf(map['workspaces']);
    final wid = _idOf(map['workspace_id']);
    workspace = workspaces.firstWhere(
      (w) => _idOf(w['id']) == wid,
      orElse: () => workspace ?? <String, dynamic>{},
    );
    await _loadAll();
  }

  Future<bool> updateMemberRole(int memberId, String newRole) async {
    final ok = await _runValue<bool>(() async {
      await client.appAuth.updateMemberRole(token!, memberId, newRole);
      await _refreshSessionMeta();
      return true;
    });
    return ok == true;
  }

  Future<bool> removeMember(int memberId) async {
    final ok = await _runValue<bool>(() async {
      await client.appAuth.removeMember(token!, memberId);
      await _refreshSessionMeta();
      return true;
    });
    return ok == true;
  }

  Future<bool> leaveWorkspace() async {
    final ok = await _runValue<bool>(() async {
      await client.appAuth.leaveWorkspace(token!);
      final raw = await client.appAuth.bootstrap();
      final map = _asMap(raw);
      if (map['needs_signup'] == true) {
        token = null;
        user = null;
        role = null;
        workspace = null;
        workspaces = [];
        needsSignup = true;
        signupEmail = _stringOf(map['email']);
        signupFullName = _stringOf(map['full_name']);
        initialized = false;
        _clearWorkspaceData();
        notifyListeners();
        return true;
      }
      await _applySession(map);
      return true;
    });
    return ok == true;
  }

  Future<Map<String, dynamic>?> createInvite(String inviteRole) =>
      _runValue<Map<String, dynamic>>(() async {
        final raw = await client.appAuth.createInvite(token!, inviteRole);
        final created = _asMap(raw);
        invites = _asList(await client.appAuth.listInvites(token!));
        return created;
      });

  Future<bool> revokeInvite(int inviteId) async {
    final ok = await _runValue<bool>(() async {
      await client.appAuth.revokeInvite(token!, inviteId);
      invites = _asList(await client.appAuth.listInvites(token!));
      return true;
    });
    return ok == true;
  }

  // -------------------------------------------------------------------------
  // UI helpers
  // -------------------------------------------------------------------------

  void clearError() {
    error = null;
    notifyListeners();
  }

  void toggleTheme() {
    lightMode = !lightMode;
    _writeLightMode(lightMode);
    notifyListeners();
  }
}
