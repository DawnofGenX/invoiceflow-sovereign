import 'package:invoiceflow_sovereign_server/src/engine/engine_types.dart';
import 'package:invoiceflow_sovereign_server/src/engine/parser.dart';
import 'package:invoiceflow_sovereign_server/src/engine/pipeline.dart';
import 'package:test/test.dart';

void main() {
  group('Multi-layout real-world invoice parser', () {
    test('1. Stripe-style side-by-side header and tabular items', () {
      const text = '''
Stripe, Inc.
INVOICE
Invoice number: ST-2026-8841   Date due: Jan 15, 2027
Date of issue: Dec 22, 2026
BILL TO
Acme Customer LLC

Description   Qty   Unit Price   Amount
Pro Plan Subscription   2   \$50.00   \$100.00
Subtotal   \$100.00
Amount due   \$100.00 USD
''';
      final p = InvoiceParser.parse(const EngineInput(rawText: text));
      expect(p.vendorName, 'Stripe, Inc.');
      expect(p.invoiceNumber, 'ST-2026-8841');
      expect(p.amountCents, 10000);
      expect(p.currency, 'USD');
      expect(p.invoiceDate, DateTime.utc(2026, 12, 22));
      expect(p.dueDate, DateTime.utc(2027, 1, 15));
      expect(p.lineItems.length, 1);
      expect(p.lineItems.first.description, 'Pro Plan Subscription');
    });

    test('2. AWS-style invoice with Total Amount Due and VAT', () {
      const text = '''
Amazon Web Services EMEA SARL
TAX INVOICE
Invoice Number   AWS-991024
Bill to: Example Corp
Subtotal   USD 1,000.00
VAT (20%)   USD 200.00
Total Amount Due   USD 1,200.00
''';
      final p = InvoiceParser.parse(const EngineInput(rawText: text));
      expect(p.vendorName, 'Amazon Web Services EMEA SARL');
      expect(p.invoiceNumber, 'AWS-991024');
      expect(p.amountCents, 120000);
      expect(p.taxAmountCents, 20000);
      expect(p.currency, 'USD');
    });

    test(
      '3. QuickBooks-style invoice skips BILL TO and extracts PO + table',
      () {
        const text = '''
Northwind Hardware Supply
INVOICE # QB-5012
P.O. Number: PO-7788
BILL TO
Contoso Buyer Corp
123 Main St

Item   QTY   RATE   AMOUNT
Widget Bolt Pack   3   \$40.00   \$120.00
Subtotal   \$120.00
BALANCE DUE   \$120.00
''';
        final p = InvoiceParser.parse(const EngineInput(rawText: text));
        expect(p.vendorName, 'Northwind Hardware Supply');
        expect(p.invoiceNumber, 'QB-5012');
        expect(p.poNumber, 'PO-7788');
        expect(p.amountCents, 12000);
        expect(p.lineItems.length, 1);
      },
    );

    test('4. Xero-style next-line labels with TOTAL USD', () {
      const text = '''
Xero Cloud Partners
TAX INVOICE
Invoice Date   Invoice Number   Reference
12 Dec 2026   INV-0492   PO-3321
TOTAL USD   \$650.00
''';
      final p = InvoiceParser.parse(const EngineInput(rawText: text));
      expect(p.invoiceNumber, 'INV-0492');
      expect(p.invoiceDate, DateTime.utc(2026, 12, 12));
      expect(p.amountCents, 65000);
      expect(p.currency, 'USD');
    });

    test('5. FATURA-style multi-column scan with TOTAL and TAX', () {
      const text = '''
Global Freight Solutions   INVOICE
Invoice No.   FAT-2026-109
Order Number   PO-4455
Date   2026-11-30
Description   Qty   Price   Total
Air Cargo Fee   1   \$400.00   \$400.00
Tax   \$40.00
TOTAL   \$440.00
''';
      final p = InvoiceParser.parse(const EngineInput(rawText: text));
      expect(p.vendorName, 'Global Freight Solutions');
      expect(p.invoiceNumber, 'FAT-2026-109');
      expect(p.poNumber, 'PO-4455');
      expect(p.amountCents, 44000);
      expect(p.taxAmountCents, 4000);
      expect(p.lineItems.length, 1);
    });

    test('6. European VAT + IBAN + DD.MM.YYYY invoice', () {
      const text = '''
Muster Components GmbH
Invoice Number: EU-8812
Invoice Date: 22.12.2026
Subtotal: €1.050,42
VAT (19%)   €199,58
Total Due: €1.250,00
IBAN: DE89 3704 0044 0532 0130 00
''';
      final p = InvoiceParser.parse(const EngineInput(rawText: text));
      expect(p.currency, 'EUR');
      expect(p.amountCents, 125000);
      expect(p.taxAmountCents, 19958);
      expect(p.invoiceDate, DateTime.utc(2026, 12, 22));
      expect(p.bankAccount, 'DE89370400440532013000');
    });

    test('7. Remit To / Wire Transfer bank block extraction', () {
      const text = '''
Pacific Logistics Ltd
Invoice # PL-4410
Total Due   \$890.00
Remit To
Bank: Silicon Valley Commercial Bank
Account No: 987654321012
''';
      final p = InvoiceParser.parse(const EngineInput(rawText: text));
      expect(p.bankName, 'Silicon Valley Commercial Bank');
      expect(p.bankAccount, '987654321012');
      expect(p.amountCents, 89000);
    });

    test('8. Next-line label-above-value header', () {
      const text = '''
Meridian Labs
INVOICE #
INV-88412
AMOUNT DUE
\$780.00
''';
      final p = InvoiceParser.parse(const EngineInput(rawText: text));
      expect(p.invoiceNumber, 'INV-88412');
      expect(p.amountCents, 78000);
    });

    test('9. Bill To customer name must NOT overwrite vendor letterhead', () {
      const text = '''
Apex Manufacturing Co
BILL TO
Company: Contoso Buyer LLC
Invoice Number: APX-120
Amount Due: \$500.00
''';
      final p = InvoiceParser.parse(const EngineInput(rawText: text));
      expect(p.vendorName, 'Apex Manufacturing Co');
      expect(p.invoiceNumber, 'APX-120');
    });

    test('10. Subtotal vs Total Due disambiguation', () {
      const text = '''
Delta Services
Invoice Number: DLT-303
Subtotal   \$200.00
Tax   \$20.00
Total Due   \$220.00
''';
      final p = InvoiceParser.parse(const EngineInput(rawText: text));
      expect(p.amountCents, 22000);
      expect(p.taxAmountCents, 2000);
    });

    test('11. Retail coffee receipt fails closed without invoice identity', () {
      const text = '''
BLUE BOTTLE COFFEE
Receipt #4412
Date: 2026-12-22 08:42
1x Oat Latte   \$6.50
Subtotal   \$6.50
Tax   \$0.55
Total   \$7.05
Paid Visa **** 4242
Thank you for visiting!
''';
      final out = runDeterministicPipeline(
        const EngineInput(fileName: 'receipt.png', rawText: text),
      );
      expect(out.parsed.invoiceNumber, isNull);
      expect(out.status, 'needs_review');
      expect(
        out.issues.any((i) => i.ruleFired == 'invoice_identity_missing'),
        isTrue,
      );
    });

    test('12. German/non-English document stays fail-closed', () {
      const text = '''
RECHNUNG
Rechnung Nr: RE-8812
Lieferant: Muster GmbH
Datum: 22.12.2026
Gesamtbetrag: EUR 1.250,00
Steuer: EUR 199,58
Bestellnummer: BE-4410
Bankverbindung: Deutsche Musterbank
IBAN: DE89370400440532013000
''';
      final out = runDeterministicPipeline(
        const EngineInput(fileName: 'german.png', rawText: text),
      );
      expect(out.status, 'needs_review');
      expect(
        out.issues.any((i) => i.ruleFired == 'invoice_identity_missing'),
        isTrue,
      );
    });
  });
}
