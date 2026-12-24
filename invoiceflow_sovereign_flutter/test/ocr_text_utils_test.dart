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
      0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00,
    ]);
    final jpg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]);
    expect(detectOcrDocumentKind(png, 'scan.bin'), OcrDocumentKind.image);
    expect(detectOcrDocumentKind(jpg, 'scan.bin'), OcrDocumentKind.image);
  });

  test('filename fallback recognizes supported extensions and rejects others', () {
    final empty = Uint8List(0);
    expect(detectOcrDocumentKind(empty, 'SCAN.JPG'), OcrDocumentKind.image);
    expect(detectOcrDocumentKind(empty, 'scan.jpeg'), OcrDocumentKind.image);
    expect(detectOcrDocumentKind(empty, 'invoice.pdf'), OcrDocumentKind.pdf);
    expect(
      () => detectOcrDocumentKind(empty, 'notes.docx'),
      throwsUnsupportedError,
    );
  });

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
    expect(joinOcrPages([' page one \n', '\npage two', '']), 'page one\n\npage two');
  });
}
