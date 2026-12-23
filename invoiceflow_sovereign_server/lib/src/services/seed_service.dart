import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../engine/bank_drift.dart';
import '../generated/protocol.dart';
import 'demo_fixtures.dart';
import 'invoice_service.dart';
import 'ledger_service.dart';

class SeedService {
  static Future<void> ensureSeeded(Session session) async {
    await LedgerService.ensureKeys(session);
    await _seedUsers(session);
    await _seedApprovalRules(session);
    await _seedVendors(session);
    await _seedPurchaseOrders(session);
    await _seedHistoricalInvoices(session);
    await _seedDemoInvoices(session);
  }

  static Future<void> _seedUsers(Session session) async {
    final seeds = [
      ('operator@demo.invoiceflow.local', 'Alex Operator', AppRole.apOperator),
      ('manager@demo.invoiceflow.local', 'Morgan Manager', AppRole.financeManager),
      ('auditor@demo.invoiceflow.local', 'Casey Auditor', AppRole.auditor),
    ];
    for (final s in seeds) {
      final existing = await AppUser.db.findFirstRow(
        session,
        where: (t) => t.email.equals(s.$1),
      );
      if (existing != null) continue;
      await AppUser.db.insertRow(
        session,
        AppUser(email: s.$1, displayName: s.$2, role: s.$3, active: true),
      );
    }
  }

  static Future<void> _seedApprovalRules(Session session) async {
    final count = await ApprovalRule.db.count(session);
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

  static Future<void> _seedVendors(Session session) async {
    if (await Vendor.db.count(session) > 0) return;
    final meridianFp =
        computeBankFingerprint('First National Bank', '1234567890');
    await Vendor.db.insertRow(
      session,
      Vendor(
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

  static Future<void> _seedPurchaseOrders(Session session) async {
    Future<void> addPo(String po, String vendor, List<Map<String, dynamic>> items) async {
      final existing = await PurchaseOrder.db.findFirstRow(
        session,
        where: (t) => t.poNumber.equals(po),
      );
      if (existing != null) return;
      final total = items.fold<int>(0, (s, it) => s + (it['total_cents'] as int));
      await PurchaseOrder.db.insertRow(
        session,
        PurchaseOrder(
          poNumber: po,
          vendorName: vendor,
          itemsJson: jsonEncode(items),
          totalCents: total,
        ),
      );
    }

    Map<String, dynamic> item(String desc, double qty, int unitCents, int totalCents) => {
          'description': desc,
          'quantity': qty,
          'unit_price_cents': unitCents,
          'total_cents': totalCents,
        };

    await addPo('PO-1001', 'Meridian Components', [item('Widget A', 1, 24000, 24000)]);
    await addPo('PO-2001', 'Meridian Components', [item('Widget B', 2, 60000, 120000)]);
    await addPo('PO-3001', 'Fresh Supplies LLC', [item('Supply Kit', 1, 120000, 120000)]);
    await addPo('PO-4001', 'Meridian Components', [item('Bulk Widget', 1, 750000, 750000)]);
    await addPo('PO-5001', 'Meridian Components', [item('Enterprise Suite', 1, 1200000, 1200000)]);
    await addPo('PO-6001', 'Legacy Works', [item('Service Fee', 1, 90000, 90000)]);
    await addPo('PO-9100', 'Meridian Components', [item('Widget A', 1, 42000, 42000)]);
    await addPo('PO-9101', 'Meridian Components', [item('Widget A', 1, 26000, 26000)]);
    await addPo('PO-9102', 'Meridian Components', [item('Widget C', 2, 15000, 30000)]);
    await addPo('PO-9105', 'Meridian Components', [item('Widget A', 1, 30000, 30000)]);
    await addPo('PO-9106', 'Meridian Components', [item('Widget A', 1, 33300, 33300)]);
  }

  static Future<void> _seedHistoricalInvoices(Session session) async {
    final existing = await Invoice.db.findFirstRow(
      session,
      where: (t) => t.invoiceNumber.equals('INV-HIST-1'),
    );
    if (existing != null) return;
    final now = DateTime.now().toUtc();
    Future<void> addHist(String number, int cents) async {
      await Invoice.db.insertRow(
        session,
        Invoice(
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
            }
          ]),
          rawText: 'Historical settled invoice seeded as vendor baseline history.',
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

    await addHist('INV-HIST-1', 800000); // $8,000
    await addHist('INV-HIST-2', 400000); // $4,000
  }

  static Future<void> _seedDemoInvoices(Session session) async {
    // Process missing fixtures by checking whether an invoice with the fixture
    // file name already exists. This also adds newly introduced fixtures to
    // existing seeded databases without duplicating old ones.
    for (final fixture in demoFixtures) {
      final exists = await Invoice.db.findFirstRow(
        session,
        where: (t) => t.sourceFileName.equals(fixture.fileName),
      );
      if (exists != null) continue;
      await InvoiceService.processInvoice(
        session,
        fileName: fixture.fileName,
        rawText: fixture.rawText,
        structured: fixture.structured,
        actor: 'operator@demo.invoiceflow.local',
        actorRole: 'operator',
      );
    }
  }
}
