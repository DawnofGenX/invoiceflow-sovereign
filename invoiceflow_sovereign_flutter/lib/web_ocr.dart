import 'dart:typed_data';

import 'src/ocr/ocr_document_kind.dart';
import 'src/ocr/ocr_text_utils.dart';
import 'src/ocr/web_ocr_engine.dart';

export 'src/ocr/ocr_document_kind.dart' show OcrDocumentKind;
export 'src/ocr/ocr_text_utils.dart' show OcrExtractionResult;

/// Extracts plain text and compact unified `0..1000` layout tokens locally in
/// the browser (CPU only, no network egress).
///
/// * PDFs: uses the PDF.js text layer per page when it passes the
///   watermark-safe native-text gate; otherwise renders the page to a canvas,
///   applies non-destructive grayscale + contrast stretch + border padding, and
///   OCRs it with the vendored English Tesseract.js model (TSV word boxes).
/// * Images: pre-decodes via `createImageBitmap`, applies 2.5x upscale + border
///   + grayscale + contrast stretch, and OCRs with Tesseract.js TSV word boxes.
///
/// Only PDF, PNG, JPG, and JPEG inputs are supported; other file types throw
/// [UnsupportedError]. Empty input returns an empty result.
Future<OcrExtractionResult> extractDocumentWithLayout(
  Uint8List bytes,
  String filename,
) async {
  if (bytes.isEmpty) {
    return const OcrExtractionResult(
      text: '',
      engine: 'none',
    );
  }
  switch (detectOcrDocumentKind(bytes, filename)) {
    case OcrDocumentKind.pdf:
      return extractDocumentFromPdf(bytes);
    case OcrDocumentKind.image:
      return extractDocumentFromImage(bytes, filename);
  }
}

/// Plain-text wrapper around [extractDocumentWithLayout] for legacy callers.
Future<String> extractDocumentText(Uint8List bytes, String filename) async =>
    (await extractDocumentWithLayout(bytes, filename)).text;
