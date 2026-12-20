import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:invoiceflow_sovereign_client/invoiceflow_sovereign_client.dart';

Map<String, dynamic> _asMap(String s) =>
    Map<String, dynamic>.from(jsonDecode(s) as Map);
List<Map<String, dynamic>> _asList(String s) =>
    (jsonDecode(s) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();

class AppState extends ChangeNotifier {
  final Client client;
  AppState(this.client);

  String? token;
  Map<String, dynamic>? user;
  String? role;
  Map<String, dynamic> metrics = {};
  List<Map<String, dynamic>> invoices = [];
  List<Map<String, dynamic>> fixtures = [];
  List<Map<String, dynamic>> vendors = [];
  Map<String, dynamic>? attestation;
  Map<String, dynamic>? keys;
  bool busy = false;
  String? error;

  bool get loggedIn => token != null;
  bool get isManager => role == 'manager';
  bool get isAuditor => role == 'auditor';
  bool get isOperator => role == 'operator';

  Future<void> _run(Future<void> Function() fn) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await fn();
    } catch (e) {
      error = _cleanError(e);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  String _cleanError(Object e) {
    final s = e.toString();
    final i = s.indexOf('Exception: ');
    return i >= 0 ? s.substring(i + 11).split('\n').first : s.split('\n').first;
  }

  Future<void> login(String roleName) async {
    await _run(() async {
      final r = _asMap(await client.appAuth.demoLogin(roleName));
      token = r['token'] as String;
      user = Map<String, dynamic>.from(r['user'] as Map);
      role = user!['role'] as String;
      await refreshAll();
    });
  }

  Future<void> logout() async {
    final t = token;
    token = null;
    user = null;
    role = null;
    metrics = {};
    invoices = [];
    fixtures = [];
    vendors = [];
    attestation = null;
    keys = null;
    notifyListeners();
    if (t != null) {
      try {
        await client.appAuth.logout(t);
      } catch (_) {}
    }
  }

  Future<void> refreshAll() async {
    final t = token;
    if (t == null) return;
    await _run(() async {
      metrics = _asMap(await client.audit.metrics(t));
      invoices = _asList(await client.invoice.listInvoices(t));
      fixtures = _asList(await client.invoice.demoFixturesList(t));
      vendors = _asList(await client.invoice.listVendors(t));
      attestation = _asMap(await client.attestation.getAttestation(t));
      keys = _asMap(await client.export.getPublicKeys(t));
    });
  }

  Future<Map<String, dynamic>> detail(int id) async {
    final t = token!;
    return _asMap(await client.invoice.getInvoice(t, id));
  }

  Future<Map<String, dynamic>> ingestDemo(String demoId) async {
    final t = token!;
    final d = _asMap(await client.invoice.ingestDemo(t, demoId));
    await refreshAll();
    return d;
  }

  Future<Map<String, dynamic>> uploadText(
    String fileName,
    String content,
  ) async {
    final t = token!;
    final b64 = base64.encode(utf8.encode(content));
    final d = _asMap(await client.invoice.uploadInvoice(t, fileName, b64));
    await refreshAll();
    return d;
  }

  Future<Map<String, dynamic>> approve(int id) async {
    final d = _asMap(await client.invoice.approve(token!, id));
    await refreshAll();
    return d;
  }

  Future<Map<String, dynamic>> reject(int id, String reason) async {
    final d = _asMap(await client.invoice.reject(token!, id, reason));
    await refreshAll();
    return d;
  }

  Future<Map<String, dynamic>> hold(int id, String reason) async {
    final d = _asMap(await client.invoice.hold(token!, id, reason));
    await refreshAll();
    return d;
  }

  Future<Map<String, dynamic>> waive(int id, String reason) async {
    final d = _asMap(await client.invoice.waive(token!, id, reason));
    await refreshAll();
    return d;
  }

  Future<void> verifyBaseline(int vendorId) async {
    await _run(() async {
      await client.invoice.verifyBankBaseline(token!, vendorId);
      await refreshAll();
    });
  }

  Future<Map<String, dynamic>> verifyLedger() async {
    final t = token!;
    return _asMap(await client.audit.verifyLedger(t));
  }

  Future<Map<String, dynamic>> exportInvoice(int id) async {
    final t = token!;
    return _asMap(await client.export.exportInvoiceBundle(t, id));
  }

  Future<Map<String, dynamic>> exportRegister() async {
    final t = token!;
    return _asMap(await client.export.exportRegisterBundle(t));
  }

  Future<Map<String, dynamic>> verifyBundle(String bundleJson) async {
    final t = token!;
    return _asMap(await client.export.verifyBundle(t, bundleJson));
  }

  Stream<AuditEntry> auditStream(int invoiceId) =>
      client.audit.auditStream(token!, invoiceId: invoiceId);

  void clearError() {
    error = null;
    notifyListeners();
  }
}
