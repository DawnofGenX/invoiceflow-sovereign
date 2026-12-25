import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:invoiceflow_sovereign/src/ocr/ocr_document_kind.dart';
import 'package:invoiceflow_sovereign/src/ocr/ocr_text_utils.dart';

void main() {
  test('PDF magic wins even when filename extension is generic', () {
    final bytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2D, 0x31]);
    expect(detectOcrDocumentKind(bytes, 'upload.bin'), OcrDocumentKind.pdf);
  });

  test('PDF magic is accepted within the first 1 KiB', () {
    final bytes = Uint8List(1024 + 5);
    bytes.setRange(1000, 1005, [0x25, 0x50, 0x44, 0x46, 0x2D]);
    expect(detectOcrDocumentKind(bytes, 'file.txt'), OcrDocumentKind.pdf);
  });

  test('PNG and JPEG signatures resolve to image OCR', () {
    final png = Uint8List.fromList([
      0x89,
      0x50,
      0x4E,
      0x47,
      0x0D,
      0x0A,
      0x1A,
      0x0A,
      0x00,
    ]);
    final jpg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]);
    expect(detectOcrDocumentKind(png, 'scan.bin'), OcrDocumentKind.image);
    expect(detectOcrDocumentKind(jpg, 'scan.bin'), OcrDocumentKind.image);
  });

  test(
    'filename fallback recognizes supported extensions and rejects others',
    () {
      final empty = Uint8List(0);
      expect(detectOcrDocumentKind(empty, 'SCAN.JPG'), OcrDocumentKind.image);
      expect(detectOcrDocumentKind(empty, 'scan.jpeg'), OcrDocumentKind.image);
      expect(detectOcrDocumentKind(empty, 'invoice.pdf'), OcrDocumentKind.pdf);
      expect(
        () => detectOcrDocumentKind(empty, 'notes.docx'),
        throwsUnsupportedError,
      );
    },
  );

  test('MIME type follows magic bytes before extension', () {
    final jpg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]);
    expect(detectImageMimeType(jpg, 'renamed.png'), 'image/jpeg');
    expect(detectImageMimeType(Uint8List(0), 'scan.png'), 'image/png');
    expect(detectImageMimeType(Uint8List(0), 'scan.jpeg'), 'image/jpeg');
  });

  test('meaningful text threshold rejects watermark-length text', () {
    expect(hasMeaningfulText('DRAFT'), isFalse);
    expect(hasMeaningfulText('A' * 31), isFalse);
    expect(hasMeaningfulText('A' * 32), isTrue);
    expect(hasMeaningfulText('CONFIDENTIAL - COPY'), isFalse);
    expect(
      hasMeaningfulText('Invoice Number: INV-1001 Vendor: Meridian Components'),
      isTrue,
    );
  });

  test('OCR page joining trims, skips empty pages, and separates pages', () {
    expect(joinOcrPages(['', '  ', '']), '');
    expect(
      joinOcrPages([' page one \n', '\npage two', '']),
      'page one\n\npage two',
    );
  });

  test(
    'out-of-order PDF spans reconstruct top-to-bottom and left-to-right',
    () {
      final text = reconstructPdfLines(const [
        PdfTextSpan(text: 'Total:', x: 40, y: 100, width: 32, height: 10),
        PdfTextSpan(text: 'INV-42', x: 86, y: 700, width: 36, height: 10),
        PdfTextSpan(text: '\$250.00', x: 78, y: 100, width: 40, height: 10),
        PdfTextSpan(text: 'Invoice:', x: 40, y: 701, width: 40, height: 10),
      ]);
      expect(text, 'Invoice: INV-42\nTotal: \$250.00');
    },
  );

  test('wide horizontal PDF gaps preserve column boundaries', () {
    final text = reconstructPdfLines(const [
      PdfTextSpan(text: 'Invoice #', x: 40, y: 700, width: 44, height: 10),
      PdfTextSpan(text: 'INV-900', x: 88, y: 700, width: 42, height: 10),
      PdfTextSpan(text: 'Amount Due', x: 320, y: 700, width: 58, height: 10),
      PdfTextSpan(text: '\$1,200.00', x: 384, y: 700, width: 48, height: 10),
    ]);
    expect(text, 'Invoice # INV-900   Amount Due \$1,200.00');
  });

  test('tight inline PDF tokens join cleanly without stray spaces', () {
    final text = reconstructPdfLines(const [
      PdfTextSpan(text: 'INV-', x: 40, y: 700, width: 22, height: 10),
      PdfTextSpan(text: '2026', x: 62, y: 700, width: 24, height: 10),
      PdfTextSpan(text: ',', x: 86, y: 700, width: 3, height: 10),
      PdfTextSpan(text: 'USD', x: 92, y: 700, width: 22, height: 10),
    ]);
    expect(text, 'INV-2026, USD');
  });

  test('hasMeaningfulPdfPage rejects watermarked scans and accepts real pages', () {
    const watermarkSpans = [
      PdfTextSpan(text: 'Confidential Copy Page 1 of 1', x: 100, y: 50),
      PdfTextSpan(text: 'Scanned by OfficeJet Pro 9015e', x: 100, y: 30),
    ];
    expect(
      hasMeaningfulPdfPage(
        watermarkSpans,
        'Confidential Copy Page 1 of 1\nScanned by OfficeJet Pro 9015e',
      ),
      isFalse,
    );

    const invoiceText =
        'Acme Industrial Supply LLC\n'
        'Invoice Number: INV-2026-0042\n'
        'Invoice Date: 2026-05-01\n'
        'Total Amount Due: USD 1,450.00';
    const invoiceSpans = [
      PdfTextSpan(text: 'Acme Industrial Supply LLC', x: 40, y: 720, width: 150),
    ];
    expect(hasMeaningfulPdfPage(invoiceSpans, invoiceText), isTrue);
  });

  test('pdfSpansToLayoutTokens flips Y to top-left and splits multi-word spans', () {
    final tokens = pdfSpansToLayoutTokens(
      const [
        PdfTextSpan(
          text: 'Invoice Number',
          x: 60,
          y: 700,
          width: 140,
          height: 20,
        ),
      ],
      600,
      800,
    );
    expect(tokens.length, 2);
    expect(tokens[0].text, 'Invoice');
    expect(tokens[0].x, 100); // 60/600 * 1000
    expect(tokens[0].y, 100); // (800 - 720) / 800 * 1000
    expect(tokens[0].h, 25); // 20/800 * 1000
    expect(tokens[0].conf, 100);
    expect(tokens[1].text, 'Number');
    expect(tokens[1].x, greaterThan(tokens[0].x + tokens[0].w - 1));
    expect(tokens[1].conf, 100);
  });

  test('parseTesseractTsvToTokens subtracts border pad and filters non-word rows', () {
    const tsv =
        'level\tpage_num\tblock_num\tpar_num\tline_num\tword_num\tleft\ttop\twidth\theight\tconf\ttext\n'
        '4\t1\t1\t1\t1\t0\t24\t24\t500\t40\t-1\t\n'
        '5\t1\t1\t1\t1\t1\t124\t74\t100\t20\t96.4\tTOTAL\n'
        '5\t1\t1\t1\t1\t2\t24\t24\t10\t10\t50\t   \n'
        '5\t1\t1\t1\t1\t3\t224\t74\t80\t20\t91.2\t\$99.50\n';
    final tokens = parseTesseractTsvToTokens(
      tsv,
      contentWidth: 1000,
      contentHeight: 500,
      pad: 24,
    );
    expect(tokens.length, 2);
    expect(tokens[0].toTuple(), ['TOTAL', 100, 100, 100, 40, 96]);
    expect(tokens[1].toTuple(), ['\$99.50', 200, 100, 80, 40, 91]);
  });

  test('encodeOcrLayoutJson enforces 380 KiB cap gracefully', () {
    final small = encodeOcrLayoutJson(
      engine: 'test-engine',
      pages: const [
        OcrLayoutPage(
          pageNumber: 1,
          width: 612,
          height: 792,
          source: 'pdf',
          unit: 'word',
          tokens: [OcrLayoutToken(text: 'HI', x: 10, y: 20, w: 30, h: 12, conf: 100)],
        ),
      ],
    );
    expect(small.omittedForSize, isFalse);
    final decoded = jsonDecode(small.layoutJson!) as Map<String, dynamic>;
    expect(decoded['v'], 1);
    expect(decoded['engine'], 'test-engine');
    expect((decoded['pages'] as List).length, 1);

    final bigTokens = List.generate(
      100,
      (i) => OcrLayoutToken(
        text: 'TOKEN_$i',
        x: 10,
        y: i,
        w: 50,
        h: 10,
        conf: 95,
      ),
    );
    final capped = encodeOcrLayoutJson(
      engine: 'test-engine',
      pages: [
        OcrLayoutPage(
          pageNumber: 1,
          width: 612,
          height: 792,
          source: 'ocr',
          unit: 'word',
          tokens: bigTokens,
        ),
      ],
      maxBytes: 256,
    );
    expect(capped.layoutJson, isNull);
    expect(capped.omittedForSize, isTrue);
  });
}
