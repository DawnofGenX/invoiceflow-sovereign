import 'dart:typed_data';

import 'src/ocr/ocr_document_kind.dart';
import 'src/ocr/web_ocr_engine.dart';

export 'src/ocr/ocr_document_kind.dart' show OcrDocumentKind;

/// Extracts plain text from a PDF or PNG/JPG/JPEG image locally in the
/// browser (CPU only, no network egress).
///
/// * PDFs: uses the PDF.js text layer per page when it contains meaningful
///   text; otherwise renders the page to a canvas and OCRs it with the
///   vendored English Tesseract.js model. Mixed text/scanned PDFs work page by
///   page. Returns all page texts concatenated with blank lines.
/// * Images: OCRs the PNG/JPEG with Tesseract.js using the vendored English
///   model.
///
/// Only PDF, PNG, JPG, and JPEG inputs are supported; other file types throw
/// [UnsupportedError]. Empty input returns an empty string. PDF.js, Tesseract.js
/// and the traineddata/worker/core assets are fetched from the app's own
/// `assets/ocr/` bundle only when this function needs them.
Future<String> extractDocumentText(Uint8List bytes, String filename) async {
  if (bytes.isEmpty) return '';
  switch (detectOcrDocumentKind(bytes, filename)) {
    case OcrDocumentKind.pdf:
      return extractTextFromPdf(bytes);
    case OcrDocumentKind.image:
      return extractTextFromImage(bytes, filename);
  }
}
