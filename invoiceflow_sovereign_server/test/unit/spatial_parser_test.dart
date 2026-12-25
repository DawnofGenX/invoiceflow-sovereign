import 'package:invoiceflow_sovereign_server/src/engine/engine_types.dart';
import 'package:invoiceflow_sovereign_server/src/engine/iban_utils.dart';
import 'package:invoiceflow_sovereign_server/src/engine/parser.dart';
import 'package:invoiceflow_sovereign_server/src/engine/pipeline.dart';
import 'package:test/test.dart';

void main() {
  test('parses space-grouped and European comma-decimal totals accurately', () {
    final p1 = InvoiceParser.parse(
      const EngineInput(
        fileName: 'za.pdf',
        rawText: '''
TAX INVOICE   Highveld Tyre & Parts (Pty) Ltd
Invoice Number:   013456
Date:   28 July 2025
TOTAL   R11 739.28
''',
      ),
    );
    expect(p1.vendorName, 'Highveld Tyre & Parts (Pty) Ltd');
    expect(p1.amountCents, 1173928);
    expect(p1.currency, 'ZAR');

    final p2 = InvoiceParser.parse(
      const EngineInput(
        fileName: 'dual.pdf',
        rawText: '''
Vaalrand Clearing & Forwarding (Pty) Ltd   TAX INVOICE
Invoice #:   2026/8313
Date:   18/11/2025
TOTAL USD   US\$ 179.62
Exchange rate: 1 USD = 18.4512 ZAR
TOTAL INVOICE AMOUNT PAYABLE   ZAR   R 3 314,20
''',
      ),
    );
    expect(p2.amountCents, 331420);
    expect(p2.currency, 'ZAR');
    expect(p2.invoiceDate, DateTime.utc(2025, 11, 18));

    final p3 = InvoiceParser.parse(
      const EngineInput(
        fileName: 'nad.pdf',
        rawText: '''
Namib Sands Transport (Pty) Ltd
Invoice #:   NS-100
Date:   16 March 2025
TOTAL   NAD 33 284.78
''',
      ),
    );
    expect(p3.amountCents, 3328478);
    expect(p3.currency, 'NAD');

    final p4 = InvoiceParser.parse(
      const EngineInput(
        fileName: 'vat_inc.pdf',
        rawText: '''
Highveld Hardware (Pty) Ltd   TAX INVOICE
Invoice Number:   IN0078338
Date:   26 August 2026
TOTAL (VAT inclusive)   ZAR 18,041.94
VAT 15% included in total   ZAR 2,353.30
''',
      ),
    );
    expect(p4.amountCents, 1804194);
    expect(p4.currency, 'ZAR');
  });

  test('handles underscored AMOUNT _DUE and OCR border-glued BPO Number', () {
    final p = InvoiceParser.parse(
      const EngineInput(
        fileName: 'scan.jpg',
        rawText: '''
INVOICE
Date: 16-Aug-2006
BPO Number :84
SUB_TOTAL : 1777.00 \$
AMOUNT _DUE : 1776.45 \$
''',
      ),
    );
    expect(p.poNumber, '84');
    expect(p.amountCents, 177645);
    expect(p.invoiceDate, DateTime.utc(2006, 8, 16));
  });

  test('Due Date before Date never overrides invoiceDate and infers DD/MM', () {
    final gb = InvoiceParser.parse(
      const EngineInput(
        fileName: 'gb.pdf',
        rawText: '''
Mersey Office Supplies Ltd
Invoice Number:   IN0003904   Due Date:   7 September 2025
Date:   8 August 2025   Terms:   30 days
TOTAL   GBP 1,499.03
''',
      ),
    );
    expect(gb.invoiceDate, DateTime.utc(2025, 8, 8));
    expect(gb.dueDate, DateTime.utc(2025, 9, 7));

    final zar = InvoiceParser.parse(
      const EngineInput(
        fileName: 'zar_date.pdf',
        rawText: '''
Kransberg Clearing & Forwarding (Pty) Ltd
Invoice No:   098052
Date:   06/02/2026
Due Date:   08/03/2026
Terms:   30 days
TOTAL   ZAR 1 966,16
''',
      ),
    );
    expect(zar.invoiceDate, DateTime.utc(2026, 2, 6));
    expect(zar.dueDate, DateTime.utc(2026, 3, 8));
  });

  test('spatial extractor skips Buyer region and finds right-column & footer sellers', () {
    const rightSellerDoc = LayoutDocument(
      version: 1,
      engine: 'test',
      pages: [
        LayoutPage(
          pageNumber: 1,
          width: 595,
          height: 841,
          source: 'ocr',
          unit: 'word',
          tokens: [
            LayoutToken(text: 'TAX', x: 70, y: 40, w: 50, h: 16, conf: 96),
            LayoutToken(text: 'INVOICE', x: 130, y: 40, w: 90, h: 16, conf: 96),
            LayoutToken(text: 'BILL_TO:', x: 68, y: 190, w: 90, h: 14, conf: 95),
            LayoutToken(text: 'Mrs.', x: 68, y: 210, w: 35, h: 12, conf: 95),
            LayoutToken(text: 'Yolanda', x: 108, y: 210, w: 65, h: 12, conf: 95),
            LayoutToken(text: 'Moses', x: 178, y: 210, w: 55, h: 12, conf: 95),
            LayoutToken(text: 'Morton-Leach', x: 560, y: 210, w: 140, h: 14, conf: 95),
            LayoutToken(text: 'Address:98324', x: 560, y: 235, w: 120, h: 12, conf: 94),
            LayoutToken(text: 'Invoice', x: 68, y: 120, w: 65, h: 12, conf: 96),
            LayoutToken(text: 'number', x: 138, y: 120, w: 60, h: 12, conf: 96),
            LayoutToken(text: '3125-883', x: 205, y: 120, w: 80, h: 12, conf: 96),
            LayoutToken(text: 'TOTAL', x: 600, y: 700, w: 65, h: 12, conf: 96),
            LayoutToken(text: ':', x: 672, y: 700, w: 8, h: 12, conf: 96),
            LayoutToken(text: '593.85', x: 688, y: 700, w: 60, h: 12, conf: 96),
            LayoutToken(text: 'EUR', x: 755, y: 700, w: 35, h: 12, conf: 96),
          ],
        ),
      ],
    );
    final rightParsed = InvoiceParser.parse(
      const EngineInput(
        fileName: 't46.jpg',
        rawText: 'fallback',
        layout: rightSellerDoc,
      ),
    );
    expect(rightParsed.vendorName, 'Morton-Leach');
    expect(rightParsed.fieldProvenance['vendorName'], isNotNull);
    expect(rightParsed.invoiceNumber, '3125-883');
    expect(rightParsed.amountCents, 59385);

    const footerSellerDoc = LayoutDocument(
      version: 1,
      engine: 'test',
      pages: [
        LayoutPage(
          pageNumber: 1,
          width: 595,
          height: 841,
          source: 'ocr',
          unit: 'word',
          tokens: [
            LayoutToken(text: 'Bill', x: 48, y: 150, w: 35, h: 12, conf: 95),
            LayoutToken(text: 'to:Robyn', x: 88, y: 150, w: 85, h: 12, conf: 95),
            LayoutToken(text: 'Thank', x: 40, y: 800, w: 55, h: 12, conf: 95),
            LayoutToken(text: 'you', x: 100, y: 800, w: 30, h: 12, conf: 95),
            LayoutToken(text: 'Address:233', x: 35, y: 890, w: 110, h: 12, conf: 95),
            LayoutToken(text: 'Bailey', x: 35, y: 921, w: 58, h: 15, conf: 96),
            LayoutToken(text: 'Group', x: 99, y: 921, w: 58, h: 15, conf: 96),
            LayoutToken(text: 'Email:ops@example.com', x: 35, y: 948, w: 190, h: 12, conf: 95),
          ],
        ),
      ],
    );
    final footerParsed = InvoiceParser.parse(
      const EngineInput(
        fileName: 't5.jpg',
        rawText: 'fallback',
        layout: footerSellerDoc,
      ),
    );
    expect(footerParsed.vendorName, 'Bailey Group');
    expect(footerParsed.fieldProvenance['vendorName']?[1], 35);
    expect(footerParsed.fieldProvenance['vendorName']?[2], 921);
  });

  test('fails closed on retail receipts without invoice number', () {
    final p = InvoiceParser.parse(
      const EngineInput(
        fileName: 'coffee.txt',
        rawText: '''
Corner Coffee Roasters
Receipt # 1042
Latte   \$4.50
Total   \$4.50
''',
      ),
    );
    expect(p.invoiceNumber, isNull);
  });

  test('classifies credit notes and statements as non-payable even for trusted vendors', () {
    const rules = [
      ApprovalRuleInfo(
        name: 'Auto',
        ruleToken: 'auto',
        minAmountCents: 0,
        maxAmountCents: 50000000,
        approverRole: 'auto',
      ),
    ];
    const trusted = VendorContext(
      name: 'Namib Sands Office Supplies (Pty) Ltd',
      bankBaselineStatus: 'locked',
      isEstablished: true,
    );
    final credit = runDeterministicPipeline(
      const EngineInput(
        fileName: 'credit.pdf',
        rawText: '''
CREDIT NOTE   Namib Sands Office Supplies (Pty) Ltd
Credit Note No:   CN032229
CREDIT TO
Kalahari Transport (Pty) Ltd
TOTAL CREDIT   N\$ 2,081.04
''',
        vendor: trusted,
        approvalRules: rules,
      ),
    );
    expect(credit.documentType, 'credit_note');
    expect(credit.status, 'rejected');

    final stmt = runDeterministicPipeline(
      const EngineInput(
        fileName: 'stmt.pdf',
        rawText: '''
ACCOUNT STATEMENT
Opening Balance   R 1,200.00
Closing Balance   R 3,400.00
''',
        vendor: trusted,
        approvalRules: rules,
      ),
    );
    expect(stmt.documentType, 'statement');
    expect(stmt.status, 'rejected');

    // A normal invoice with a "Credit Applied" line remains an invoice.
    final inv = InvoiceParser.parse(
      const EngineInput(
        fileName: 'credit_applied.pdf',
        rawText: '''
Acme Supply LLC
Invoice #:   ACM-200
Date:   05/12/2025
Subtotal   \$200.00
Credit Applied   -\$20.00
Total Due   \$180.00
''',
      ),
    );
    expect(inv.documentType, 'invoice');
    expect(inv.amountCents, 18000);
  });

  test('Seller: Client: never picks Client: and anchors seller below label', () {
    const doc = LayoutDocument(
      version: 1,
      engine: 'test',
      pages: [
        LayoutPage(
          pageNumber: 1,
          width: 600,
          height: 800,
          source: 'ocr',
          unit: 'word',
          tokens: [
            LayoutToken(text: 'Invoice', x: 50, y: 40, w: 60, h: 12, conf: 96),
            LayoutToken(text: 'no:', x: 115, y: 40, w: 28, h: 12, conf: 96),
            LayoutToken(text: '97159829', x: 150, y: 40, w: 75, h: 12, conf: 96),
            LayoutToken(text: 'Seller:', x: 50, y: 120, w: 55, h: 12, conf: 96),
            LayoutToken(text: 'Client:', x: 520, y: 120, w: 55, h: 12, conf: 96),
            LayoutToken(text: 'Bradley-Andrade', x: 50, y: 142, w: 140, h: 13, conf: 95),
            LayoutToken(text: 'Castro', x: 520, y: 142, w: 60, h: 13, conf: 95),
            LayoutToken(text: 'PLC', x: 585, y: 142, w: 35, h: 13, conf: 95),
            LayoutToken(text: 'Date', x: 50, y: 65, w: 40, h: 12, conf: 96),
            LayoutToken(text: 'of', x: 95, y: 65, w: 18, h: 12, conf: 96),
            LayoutToken(text: 'issue:', x: 118, y: 65, w: 48, h: 12, conf: 96),
            LayoutToken(text: '06/02/2015', x: 172, y: 65, w: 90, h: 12, conf: 96),
            LayoutToken(text: 'Lake', x: 50, y: 165, w: 40, h: 12, conf: 95),
            LayoutToken(text: 'Jonathan,', x: 95, y: 165, w: 75, h: 12, conf: 95),
            LayoutToken(text: 'RI', x: 176, y: 165, w: 20, h: 12, conf: 95),
            LayoutToken(text: '12335', x: 200, y: 165, w: 50, h: 12, conf: 95),
            LayoutToken(text: 'VAT', x: 50, y: 400, w: 35, h: 12, conf: 95),
            LayoutToken(text: '[%]', x: 90, y: 400, w: 25, h: 12, conf: 95),
            LayoutToken(text: 'Total', x: 400, y: 600, w: 45, h: 12, conf: 96),
            LayoutToken(text: '\$', x: 450, y: 600, w: 10, h: 12, conf: 96),
            LayoutToken(text: '978,12', x: 465, y: 600, w: 60, h: 12, conf: 96),
          ],
        ),
      ],
    );
    final p = InvoiceParser.parse(
      const EngineInput(
        fileName: 'kata.jpg',
        rawText: 'Invoice no: 97159829\nSeller:   Client:\nBradley-Andrade   Castro PLC',
        layout: doc,
      ),
    );
    expect(p.vendorName, 'Bradley-Andrade');
    expect(p.invoiceDate, DateTime.utc(2015, 6, 2)); // US state+ZIP beats bare VAT
  });

  test('IBAN mod-97 validation and unique single-char OCR repair', () {
    expect(isValidIbanMod97('DE89 3704 0044 0532 0130 00'), isTrue);
    expect(isValidIbanMod97('DE89 3704 0044 0532 0130 01'), isFalse);
    // Check digit slot O->0 normalized directly:
    expect(
      normalizeAndRepairIbanOcr('DE89370400440532013000'.replaceRange(2, 3, '8')),
      'DE89370400440532013000',
    );
    expect(
      normalizeAndRepairIbanOcr('GBO8KXQT197119711661357354').substring(0, 4),
      'GB08',
    );
    // Single OCR confusion in BBAN repaired uniquely when mod-97 matches:
    expect(
      normalizeAndRepairIbanOcr('DE8937040044O532013000'),
      'DE89370400440532013000',
    );
  });

  test('PSM 11 artifacts: rejects INVOICE #, reads clipped NVOICE #, drops specks', () {
    const doc = LayoutDocument(
      version: 1,
      engine: 'tesseract-5.1.1-psm11',
      pages: [
        LayoutPage(
          pageNumber: 1,
          width: 595,
          height: 841,
          source: 'ocr',
          unit: 'word',
          tokens: [
            LayoutToken(text: 'White', x: 40, y: 33, w: 50, h: 12, conf: 97),
            LayoutToken(text: 'i', x: 93, y: 33, w: 4, h: 2, conf: 10),
            LayoutToken(text: 'and', x: 100, y: 33, w: 32, h: 12, conf: 97),
            LayoutToken(text: 'Sons', x: 138, y: 33, w: 45, h: 12, conf: 96),
            LayoutToken(text: 'Address:10', x: 40, y: 60, w: 90, h: 11, conf: 95),
            LayoutToken(text: 'INVOICE', x: 600, y: 50, w: 80, h: 14, conf: 96),
            LayoutToken(text: '#', x: 686, y: 50, w: 12, h: 14, conf: 95),
            LayoutToken(text: '8Y2M2d-282', x: 704, y: 50, w: 100, h: 14, conf: 92),
          ],
        ),
      ],
    );
    final p = InvoiceParser.parse(
      const EngineInput(
        fileName: 'psm11.jpg',
        rawText: "INVOICE # 8Y2M2d-282\n'NVOICE # 0864-948",
        layout: doc,
      ),
    );
    expect(p.vendorName, 'White and Sons');
    expect(p.invoiceNumber, '8Y2M2d-282');

    final clipped = InvoiceParser.parse(
      const EngineInput(
        fileName: 'clipped.jpg',
        rawText: "Robinson-Carson\n'NVOICE # 0864-948\nTOTAL : 320.23 EUR",
      ),
    );
    expect(clipped.vendorName, 'Robinson-Carson');
    expect(clipped.invoiceNumber, '0864-948');
  });
}
