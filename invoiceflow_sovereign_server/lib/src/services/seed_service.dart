import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import '../engine/bank_drift.dart';
import '../generated/protocol.dart';
import 'demo_fixtures.dart';
import 'invoice_service.dart';
import 'ledger_service.dart';
import 'workspace_service.dart';

class SeedService {
  static bool isSeededDemoEmail(String email) =>
      email.trim().toLowerCase().endsWith('@demo.invoiceflow.local');

  static String? resolveSeedPassword({
    required Map<String, String> passwords,
    required Map<String, String> environment,
    required String passwordKey,
    required String envKey,
  }) {
    final fromPasswords = passwords[passwordKey]?.trim();
    if (fromPasswords != null && fromPasswords.isNotEmpty) return fromPasswords;
    final fromEnv = environment[envKey]?.trim();
    if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
    return null;
  }

  static String? _seedPassword(
    Session session,
    String passwordKey,
    String envKey,
  ) => resolveSeedPassword(
    passwords: session.passwords,
    environment: Platform.environment,
    passwordKey: passwordKey,
    envKey: envKey,
  );

  static Future<String?> reconcileDemoAuthAccount({
    required String email,
    required String? existingAuthUserId,
    required String? configuredPassword,
    required Future<String?> Function() findExistingAuthUserId,
    required Future<String> Function(String password) createAuthAccount,
    required Future<void> Function(String password) updatePassword,
    bool syncDemoPasswords = false,
    void Function(String message)? logWarning,
  }) async {
    final pwd = configuredPassword?.trim();
    final hasPwd = pwd != null && pwd.isNotEmpty;
    final isDemo = isSeededDemoEmail(email);

    if (existingAuthUserId != null) {
      if (syncDemoPasswords && isDemo && hasPwd) {
        await updatePassword(pwd);
      }
      return existingAuthUserId;
    }

    final found = await findExistingAuthUserId();
    if (found != null) {
      if (syncDemoPasswords && isDemo && hasPwd) {
        await updatePassword(pwd);
      }
      return found;
    }

    if (!hasPwd) {
      logWarning?.call(
        'Skipping auth account creation for seeded user $email: '
        'no password configured in passwords.yaml or environment.',
      );
      return null;
    }

    return createAuthAccount(pwd);
  }

  static Future<void> ensureSeeded(
    Session session, {
    bool syncDemoPasswords = false,
  }) async {
    final workspace = await WorkspaceService.ensureDemoWorkspace(session);
    final workspaceId = workspace.id!;
    await LedgerService.ensureKeys(session, workspaceId);
    await _seedUsers(
      session,
      workspaceId,
      syncDemoPasswords: syncDemoPasswords,
    );
    await WorkspaceService.seedDefaultRules(session, workspaceId);
    await _seedVendors(session, workspaceId);
    await _seedPurchaseOrders(session, workspaceId);
    await _seedHistoricalInvoices(session, workspaceId);
    await _seedDemoInvoices(session, workspaceId);
  }

  static Future<void> _ensureAuthAccount(
    Session session,
    AppUser user,
    String? password, {
    required bool syncDemoPasswords,
  }) async {
    if (user.authUserId != null &&
        (!syncDemoPasswords ||
            !isSeededDemoEmail(user.email) ||
            (password?.trim().isEmpty ?? true))) {
      return;
    }
    final EmailIdp auth;
    try {
      auth = AuthServices.instance.emailIdp;
    } on StateError {
      // Serverpod initializes AuthServices in server.dart; isolated test
      // sessions without auth configuration can still seed app users.
      return;
    }
    final authUserId = await reconcileDemoAuthAccount(
      email: user.email,
      existingAuthUserId: user.authUserId,
      configuredPassword: password,
      syncDemoPasswords: syncDemoPasswords,
      findExistingAuthUserId: () async {
        final account = await auth.admin.findAccount(
          session,
          email: user.email,
        );
        return account?.authUserId.toString();
      },
      createAuthAccount: (pwd) async {
        final created = await const AuthUsers().create(session);
        final createdId = created.id;
        await auth.admin.createEmailAuthentication(
          session,
          authUserId: createdId,
          email: user.email,
          password: pwd,
        );
        try {
          await const UserProfiles().createUserProfile(
            session,
            createdId,
            UserProfileData(email: user.email, fullName: user.displayName),
          );
        } catch (_) {
          // Profile may already exist in upgraded databases.
        }
        return createdId.toString();
      },
      updatePassword: (pwd) async {
        try {
          await auth.admin.setPassword(
            session,
            email: user.email,
            password: pwd,
          );
        } on EmailAccountNotFoundException {
          session.log(
            'Skipping password sync for ${user.email}: email account not found.',
            level: LogLevel.warning,
          );
        }
      },
      logWarning: (msg) => session.log(msg, level: LogLevel.warning),
    );
    if (authUserId != null && authUserId != user.authUserId) {
      await AppUser.db.updateRow(
        session,
        user..authUserId = authUserId,
      );
    }
  }

  static Future<void> _seedUsers(
    Session session,
    int workspaceId, {
    required bool syncDemoPasswords,
  }) async {
    final seeds = [
      (
        'operator@demo.invoiceflow.local',
        'Alex Operator',
        AppRole.apOperator,
        _seedPassword(
          session,
          'demoOperatorPassword',
          'DEMO_OPERATOR_PASSWORD',
        ),
      ),
      (
        'manager@demo.invoiceflow.local',
        'Morgan Manager',
        AppRole.financeManager,
        _seedPassword(
          session,
          'demoManagerPassword',
          'DEMO_MANAGER_PASSWORD',
        ),
      ),
      (
        'auditor@demo.invoiceflow.local',
        'Casey Auditor',
        AppRole.auditor,
        _seedPassword(
          session,
          'demoAuditorPassword',
          'DEMO_AUDITOR_PASSWORD',
        ),
      ),
    ];
    for (final s in seeds) {
      var user = await AppUser.db.findFirstRow(
        session,
        where: (t) => t.email.equals(s.$1),
      );
      user ??= await AppUser.db.insertRow(
        session,
        AppUser(
          email: s.$1,
          displayName: s.$2,
          role: s.$3,
          active: true,
        ),
      );
      await _ensureAuthAccount(
        session,
        user,
        s.$4,
        syncDemoPasswords: syncDemoPasswords,
      );
      await WorkspaceService.ensureMembership(
        session,
        userId: user.id!,
        workspaceId: workspaceId,
        role: s.$3,
      );
    }
  }

  static Future<void> _seedVendors(Session session, int workspaceId) async {
    final count = await Vendor.db.count(
      session,
      where: (t) => t.workspaceId.equals(workspaceId),
    );
    if (count > 0) return;
    final meridianFp = computeBankFingerprint(
      'First National Bank',
      '1234567890',
    );
    await Vendor.db.insertRow(
      session,
      Vendor(
        workspaceId: workspaceId,
        name: 'Meridian Components',
        normalizedName: 'MERIDIANCOMPONENTS',
        bankName: 'First National Bank',
        bankAccountLast4: '7890',
        bankFingerprint: meridianFp,
        bankBaselineStatus: BankBaselineStatus.locked,
        bankVerifiedAt: DateTime.now().toUtc(),
        isEstablished: true,
      ),
    );
    await Vendor.db.insertRow(
      session,
      Vendor(
        workspaceId: workspaceId,
        name: 'Legacy Works',
        normalizedName: 'LEGACYWORKS',
        bankName: 'Old Bank',
        bankAccountLast4: '6666',
        bankFingerprint: null,
        bankBaselineStatus: BankBaselineStatus.unverified_legacy,
        isEstablished: true,
      ),
    );
    await Vendor.db.insertRow(
      session,
      Vendor(
        workspaceId: workspaceId,
        name: 'Fresh Supplies LLC',
        normalizedName: 'FRESHSUPPLIESLLC',
        bankName: 'New Bank',
        bankAccountLast4: '1111',
        bankFingerprint: null,
        bankBaselineStatus: BankBaselineStatus.unverified_legacy,
        isEstablished: false,
      ),
    );
  }

  static Future<void> _seedPurchaseOrders(
    Session session,
    int workspaceId,
  ) async {
    Future<void> addPo(
      String po,
      String vendor,
      List<Map<String, dynamic>> items,
    ) async {
      final existing = await PurchaseOrder.db.findFirstRow(
        session,
        where: (t) => t.workspaceId.equals(workspaceId) & t.poNumber.equals(po),
      );
      if (existing != null) return;
      final total = items.fold<int>(
        0,
        (s, it) => s + (it['total_cents'] as int),
      );
      await PurchaseOrder.db.insertRow(
        session,
        PurchaseOrder(
          workspaceId: workspaceId,
          poNumber: po,
          vendorName: vendor,
          itemsJson: jsonEncode(items),
          totalCents: total,
        ),
      );
    }

    Map<String, dynamic> item(
      String desc,
      double qty,
      int unitCents,
      int totalCents,
    ) => {
      'description': desc,
      'quantity': qty,
      'unit_price_cents': unitCents,
      'total_cents': totalCents,
    };

    await addPo('PO-1001', 'Meridian Components', [
      item('Widget A', 1, 24000, 24000),
    ]);
    await addPo('PO-2001', 'Meridian Components', [
      item('Widget B', 2, 60000, 120000),
    ]);
    await addPo('PO-3001', 'Fresh Supplies LLC', [
      item('Supply Kit', 1, 120000, 120000),
    ]);
    await addPo('PO-4001', 'Meridian Components', [
      item('Bulk Widget', 1, 750000, 750000),
    ]);
    await addPo('PO-5001', 'Meridian Components', [
      item('Enterprise Suite', 1, 1200000, 1200000),
    ]);
    await addPo('PO-6001', 'Legacy Works', [
      item('Service Fee', 1, 90000, 90000),
    ]);
    await addPo('PO-9100', 'Meridian Components', [
      item('Widget A', 1, 42000, 42000),
    ]);
    await addPo('PO-9101', 'Meridian Components', [
      item('Widget A', 1, 26000, 26000),
    ]);
    await addPo('PO-9102', 'Meridian Components', [
      item('Widget C', 2, 15000, 30000),
    ]);
    await addPo('PO-9105', 'Meridian Components', [
      item('Widget A', 1, 30000, 30000),
    ]);
    await addPo('PO-9106', 'Meridian Components', [
      item('Widget A', 1, 33300, 33300),
    ]);
  }

  static Future<void> _seedHistoricalInvoices(
    Session session,
    int workspaceId,
  ) async {
    final existing = await Invoice.db.findFirstRow(
      session,
      where: (t) =>
          t.workspaceId.equals(workspaceId) &
          t.invoiceNumber.equals('INV-HIST-1'),
    );
    if (existing != null) return;
    final now = DateTime.now().toUtc();
    Future<void> addHist(String number, int cents) async {
      await Invoice.db.insertRow(
        session,
        Invoice(
          workspaceId: workspaceId,
          invoiceNumber: number,
          vendorName: 'Meridian Components',
          amountCents: cents,
          currency: 'USD',
          poNumber: 'PO-HIST',
          bankName: 'First National Bank',
          bankAccount: '1234567890',
          bankAccountLast4: '7890',
          lineItemsJson: jsonEncode([
            {
              'description': 'Historical settled purchase',
              'quantity': 1,
              'unit_price_cents': cents,
              'total_cents': cents,
            },
          ]),
          rawText:
              'Historical settled invoice seeded as vendor baseline history.',
          sourceFileName: 'seed_$number.json',
          documentType: 'invoice',
          status: InvoiceStatus.paid,
          extractedFieldsJson: jsonEncode({
            'invoice_number': number,
            'vendor_name': 'Meridian Components',
            'amount_cents': cents,
          }),
          issuesJson: '[]',
          brief: 'Historical settled invoice (seeded vendor history).',
          createdAt: now,
          updatedAt: now,
        ),
      );
    }

    await addHist('INV-HIST-1', 800000);
    await addHist('INV-HIST-2', 400000);
  }

  static Future<void> _seedDemoInvoices(
    Session session,
    int workspaceId,
  ) async {
    for (final fixture in demoFixtures) {
      final exists = await Invoice.db.findFirstRow(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) &
            t.sourceFileName.equals(fixture.fileName),
      );
      if (exists != null) continue;
      await InvoiceService.processInvoice(
        session,
        workspaceId: workspaceId,
        fileName: fixture.fileName,
        rawText: fixture.rawText,
        structured: fixture.structured,
        actor: 'operator@demo.invoiceflow.local',
        actorRole: 'operator',
      );
    }
  }
}
