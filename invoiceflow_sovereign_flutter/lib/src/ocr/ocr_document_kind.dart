import 'dart:typed_data';

/// Document formats handled by local browser OCR.
enum OcrDocumentKind { pdf, image }

const List<int> _pdfMagic = [0x25, 0x50, 0x44, 0x46, 0x2D]; // %PDF-
const List<int> _pngMagic = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
const List<int> _jpegMagic = [0xFF, 0xD8, 0xFF];

/// Resolves which local OCR pipeline should handle [bytes].
///
/// File magic bytes win over the filename extension (PDF magic may appear
/// after up to 1 KiB of leading bytes, as the PDF spec allows). Falls back to
/// the filename extension and throws [UnsupportedError] for anything other
/// than PDF, PNG, JPG, or JPEG.
OcrDocumentKind detectOcrDocumentKind(Uint8List bytes, String filename) {
  if (_containsPdfMagic(bytes)) return OcrDocumentKind.pdf;
  if (_startsWith(bytes, _pngMagic) || _startsWith(bytes, _jpegMagic)) {
    return OcrDocumentKind.image;
  }
  switch (_extension(filename)) {
    case 'pdf':
      return OcrDocumentKind.pdf;
    case 'png':
    case 'jpg':
    case 'jpeg':
      return OcrDocumentKind.image;
    default:
      throw UnsupportedError(
        'Local OCR supports PDF, PNG, JPG, and JPEG files '
        '(received "$filename").',
      );
  }
}

/// Best-effort MIME type for an image passed to Tesseract.js.
String detectImageMimeType(Uint8List bytes, String filename) {
  if (_startsWith(bytes, _pngMagic)) return 'image/png';
  if (_startsWith(bytes, _jpegMagic)) return 'image/jpeg';
  switch (_extension(filename)) {
    case 'png':
      return 'image/png';
    case 'jpg':
    case 'jpeg':
      return 'image/jpeg';
    default:
      return 'application/octet-stream';
  }
}

String _extension(String filename) {
  final dot = filename.lastIndexOf('.');
  if (dot < 0 || dot == filename.length - 1) return '';
  return filename.substring(dot + 1).toLowerCase();
}

bool _startsWith(Uint8List bytes, List<int> magic) {
  if (bytes.length < magic.length) return false;
  for (var i = 0; i < magic.length; i++) {
    if (bytes[i] != magic[i]) return false;
  }
  return true;
}

bool _containsPdfMagic(Uint8List bytes) {
  final limit = bytes.length < 1024 ? bytes.length : 1024;
  final lastStart = limit - _pdfMagic.length;
  for (var start = 0; start <= lastStart; start++) {
    var matched = true;
    for (var i = 0; i < _pdfMagic.length; i++) {
      if (bytes[start + i] != _pdfMagic[i]) {
        matched = false;
        break;
      }
    }
    if (matched) return true;
  }
  return false;
}
