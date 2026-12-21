import 'dart:convert';
import 'dart:io' show ZLibCodec;
import 'dart:typed_data';

import 'package:invoiceflow_sovereign_server/src/engine/engine_types.dart';
import 'package:invoiceflow_sovereign_server/src/engine/parser.dart';
import 'package:invoiceflow_sovereign_server/src/engine/pdf_text.dart';
import 'package:test/test.dart';

Uint8List _pdfWithStream(List<int> streamBytes, {bool flate = true}) {
  final header = utf8.encode('%PDF-1.4\n1 0 obj\n<< /Type /Catalog >>\nendobj\n');
  final dict = utf8.encode(
      '4 0 obj\n<< /Length ${streamBytes.length}${flate ? ' /Filter /FlateDecode' : ''} >>\nstream\n');
  final footer = utf8.encode('\nendstream\nendobj\n%%EOF\n');
  return Uint8List.fromList([...header, ...dict, ...streamBytes, ...footer]);
}

void main() {
  final content = '''
BT
/F1 12 Tf
72 720 Td
(Vendor Name: Meridian Components) Tj
0 -18 Td
(Invoice Number: INV-PDF-1) Tj
0 -18 Td
(Amount: \$420.00) Tj
0 -18 Td
(PO Number: PO-9100) Tj
0 -18 Td
(Bank Name: First National Bank) Tj
0 -18 Td
(Bank Account: 1234567890) Tj
0 -18 Td
(Line Item: Widget A | Qty: 1 | Unit Price: \$420.00 | Total: \$420.00) Tj
ET
''';

  test('extracts digital text-layer PDF (FlateDecode + Tj/TJ) and parses fields', () {
    final compressed = ZLibCodec().encode(utf8.encode(content));
    final pdf = _pdfWithStream(compressed, flate: true);
    final res = extractPdfText(pdf);
    expect(res.isPdf, isTrue);
    expect(res.encrypted, isFalse);
    expect(res.hasText, isTrue);
    expect(res.text, contains('Vendor Name: Meridian Components'));
    expect(res.text, contains('Invoice Number: INV-PDF-1'));
    expect(res.text, contains('Line Item: Widget A'));
    final parsed = InvoiceParser.parse(EngineInput(
      fileName: 'digital_invoice.pdf',
      rawText: res.text,
    ));
    expect(parsed.documentType, 'invoice');
    expect(parsed.vendorName, 'Meridian Components');
    expect(parsed.invoiceNumber, 'INV-PDF-1');
    expect(parsed.amountCents, 42000);
    expect(parsed.poNumber, 'PO-9100');
    expect(parsed.bankName, 'First National Bank');
    expect(parsed.bankAccount, '1234567890');
    expect(parsed.lineItems, hasLength(1));
    expect(parsed.lineItems.first.description, 'Widget A');
    expect(parsed.lineItems.first.quantity, 1);
    expect(parsed.lineItems.first.unitPriceCents, 42000);
    expect(parsed.lineItems.first.totalCents, 42000);
  });

  test('uncompressed PDF with TJ array and UTF-16BE hex string extracts text', () {
    final utf16 = <int>[0xFE, 0xFF];
    for (final unit in 'Vendor Name: Meridian Components'.codeUnits) {
      utf16.add((unit >> 8) & 0xFF);
      utf16.add(unit & 0xFF);
    }
    final hex = utf16.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    final c = 'BT /F1 12 Tf 72 720 Td <$hex> Tj ET';
    final res = extractPdfText(_pdfWithStream(utf8.encode(c), flate: false));
    expect(res.hasText, isTrue);
    expect(res.text, contains('Vendor Name: Meridian Components'));
  });

  test('image-only / scanned PDF fails closed with no text', () {
    final pdf = _pdfWithStream(utf8.encode('q 100 0 0 100 0 0 cm /Im1 Do Q'), flate: false);
    final res = extractPdfText(pdf);
    expect(res.isPdf, isTrue);
    expect(res.hasText, isFalse);
    expect(res.error, contains('no text layer'));
  });

  test('encrypted PDF and non-PDF are rejected', () {
    final enc = utf8.encode('%PDF-1.4\n1 0 obj << /Encrypt 2 0 R >> endobj\n%%EOF');
    final r1 = extractPdfText(Uint8List.fromList(enc));
    expect(r1.isPdf, isTrue);
    expect(r1.encrypted, isTrue);
    expect(r1.hasText, isFalse);
    final r2 = extractPdfText(Uint8List.fromList(utf8.encode('not a pdf')));
    expect(r2.isPdf, isFalse);
  });
}
