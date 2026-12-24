/// Browser-local OCR engine backed by assets vendored under `assets/ocr/`.
///
/// Bundled runtime versions (all fetched from the app's own origin — no CDN
/// or external network access at runtime):
///
/// * tesseract.js 5.1.1
///   - `tesseract/tesseract.min.js` (66,695 B)
///   - `tesseract/worker.min.js` (123,724 B)
/// * tesseract.js-core 5.1.1 (SIMD + LSTM build, wasm inlined as base64)
///   - `tesseract/tesseract-core-simd-lstm.wasm.js` (3,938,657 B)
/// * @tesseract.js-data/eng 1.0.0 (`4.0.0_best_int`)
///   - `tessdata/eng.traineddata.gz` (2,952,873 B)
/// * pdfjs-dist 3.11.174 (UMD builds)
///   - `pdfjs/pdf.min.js` (320,004 B)
///   - `pdfjs/pdf.worker.min.js` (1,087,212 B)
///   - `pdfjs/standard_fonts/` (16 files, ~800 KB)
///
/// Tesseract.js runs on the CPU in a Web Worker; the single vendored core is
/// the WebAssembly SIMD + LSTM build (Chrome/Edge 91+, Firefox 89+,
/// Safari 16.4+). Flutter web serves declared pubspec assets beneath
/// `<base href>` + `assets/`, so `assets/ocr/x` resolves to `assets/assets/ocr/x`.
library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'ocr_document_kind.dart';
import 'ocr_text_utils.dart';

const int _tesseractOemLstmOnly = 1;
const int _maxPdfRenderDimension = 2400;
const double _targetPdfRenderScale = 2.0;
const double _pdfLineYTolerance = 2.5;

final Map<String, Future<void>> _scriptLoads = {};

/// Resolves a path under `assets/ocr/` to an absolute URL against the app's
/// `<base href>` (via `document.baseURI`), including sub-path deployments.
String _ocrAssetUrl(String relativePath) {
  final base = Uri.parse(web.document.baseURI);
  return base.resolve('assets/assets/ocr/$relativePath').toString();
}

bool _isGlobalDefined(String name) => globalContext.has(name);

Future<void> _loadScriptOnce({
  required String id,
  required String url,
  required bool Function() isLoaded,
}) {
  if (isLoaded()) return Future<void>.value();
  final inFlight = _scriptLoads[id];
  if (inFlight != null) return inFlight;

  final completer = Completer<void>();
  final script = web.HTMLScriptElement()
    ..src = url
    ..async = false;
  script.setAttribute('data-ocr-script', id);
  script.addEventListener(
    'load',
    ((web.Event _) {
      if (!completer.isCompleted) completer.complete();
    }).toJS,
  );
  script.addEventListener(
    'error',
    ((web.Event _) {
      _scriptLoads.remove(id);
      script.remove();
      if (!completer.isCompleted) {
        completer.completeError(
          StateError('Failed to load local OCR asset: $url'),
        );
      }
    }).toJS,
  );

  final future = completer.future;
  _scriptLoads[id] = future;
  web.document.head!.append(script);
  return future;
}

Future<void> _ensurePdfJsLoaded() async {
  await _loadScriptOnce(
    id: 'pdfjs',
    url: _ocrAssetUrl('pdfjs/pdf.min.js'),
    isLoaded: () => _isGlobalDefined('pdfjsLib'),
  );
  final pdfjs = globalContext['pdfjsLib'] as JSObject;
  final workerOptions = pdfjs['GlobalWorkerOptions'] as JSObject;
  workerOptions['workerSrc'] = _ocrAssetUrl('pdfjs/pdf.worker.min.js').toJS;
}

Future<void> _ensureTesseractLoaded() async {
  await _loadScriptOnce(
    id: 'tesseract',
    url: _ocrAssetUrl('tesseract/tesseract.min.js'),
    isLoaded: () => _isGlobalDefined('Tesseract'),
  );
}

Future<JSAny?> _awaitPromise(JSAny? promise) => (promise as JSPromise).toDart;

/// A Tesseract.js worker configured exclusively with local asset URLs.
class _TesseractSession {
  _TesseractSession(this._worker);

  final JSObject _worker;
  bool _terminated = false;

  static final JSObject _recognizeOptions = JSObject();
  static final JSObject _recognizeOutput =
      <String, Object?>{
            'text': true,
            'blocks': false,
            'hocr': false,
            'tsv': false,
          }.jsify()
          as JSObject;

  static Future<_TesseractSession> create() async {
    await _ensureTesseractLoaded();
    final tesseract = globalContext['Tesseract'] as JSObject;
    final options =
        <String, Object?>{
              'workerPath': _ocrAssetUrl('tesseract/worker.min.js'),
              'corePath': _ocrAssetUrl(
                'tesseract/tesseract-core-simd-lstm.wasm.js',
              ),
              'langPath': _ocrAssetUrl('tessdata'),
              'workerBlobURL': false,
              'gzip': true,
            }.jsify()
            as JSObject;
    final worker = await _awaitPromise(
      tesseract.callMethod<JSAny?>(
        'createWorker'.toJS,
        'eng'.toJS,
        _tesseractOemLstmOnly.toJS,
        options,
      ),
    );
    return _TesseractSession(worker as JSObject);
  }

  Future<String> recognizeImageBytes(Uint8List bytes, String mimeType) {
    final blob = web.Blob(
      <web.BlobPart>[bytes.toJS].toJS,
      web.BlobPropertyBag(type: mimeType),
    );
    return _recognize(blob);
  }

  Future<String> recognizeCanvas(web.HTMLCanvasElement canvas) =>
      _recognize(canvas);

  Future<String> _recognize(JSObject image) async {
    final result = await _awaitPromise(
      _worker.callMethod<JSAny?>(
        'recognize'.toJS,
        image,
        _recognizeOptions,
        _recognizeOutput,
      ),
    );
    final data = (result as JSObject)['data'] as JSObject?;
    if (data == null) return '';
    final text = data['text'] as JSString?;
    return text?.toDart ?? '';
  }

  Future<void> terminate() async {
    if (_terminated) return;
    _terminated = true;
    try {
      await _awaitPromise(_worker.callMethod<JSAny?>('terminate'.toJS));
    } catch (_) {
      // Tesseract worker teardown is best-effort; the page unloads it anyway.
    }
  }
}

Future<String> extractTextFromImage(Uint8List bytes, String filename) async {
  final session = await _TesseractSession.create();
  try {
    final text = await session.recognizeImageBytes(
      bytes,
      detectImageMimeType(bytes, filename),
    );
    return text.trim();
  } finally {
    await session.terminate();
  }
}

Future<String> extractTextFromPdf(Uint8List bytes) async {
  await _ensurePdfJsLoaded();
  final pdfjs = globalContext['pdfjsLib'] as JSObject;
  // Copy the bytes: PDF.js transfers the `data` buffer to its worker, and
  // detaching the caller's buffer would break later uploads of the same file.
  final dataCopy = Uint8List.fromList(bytes);
  final options =
      <String, Object?>{
            'data': dataCopy.toJS,
            'standardFontDataUrl': _ocrAssetUrl('pdfjs/standard_fonts/'),
            'isEvalSupported': false,
          }.jsify()
          as JSObject;
  final loadingTask = pdfjs.callMethod<JSObject>('getDocument'.toJS, options);
  _TesseractSession? ocr;
  try {
    final pdfDocument = await _awaitPromise(loadingTask['promise']) as JSObject;
    final pageCount = (pdfDocument['numPages'] as JSNumber).toDartInt;
    final pageTexts = <String>[];
    for (var pageNumber = 1; pageNumber <= pageCount; pageNumber++) {
      final page =
          await _awaitPromise(
                pdfDocument.callMethod<JSAny?>(
                  'getPage'.toJS,
                  pageNumber.toJS,
                ),
              )
              as JSObject;
      final textLayer = await _extractPdfPageText(page);
      if (hasMeaningfulText(textLayer)) {
        pageTexts.add(textLayer);
      } else {
        final session = ocr ??= await _TesseractSession.create();
        pageTexts.add(await _ocrPdfPage(session, page));
      }
    }
    return joinOcrPages(pageTexts);
  } finally {
    await ocr?.terminate();
    try {
      await _awaitPromise(loadingTask.callMethod<JSAny?>('destroy'.toJS));
    } catch (_) {
      // The loading task may already be destroyed after a failed open.
    }
  }
}

Future<String> _extractPdfPageText(JSObject page) async {
  final content =
      await _awaitPromise(page.callMethod<JSAny?>('getTextContent'.toJS))
          as JSObject;
  final itemsAny = content['items'];
  if (itemsAny == null) return '';
  final items = (itemsAny as JSArray<JSAny?>).toDart;

  final lines = <String>[];
  var lineTokens = <String>[];
  double? lineY;

  void flushLine() {
    if (lineTokens.isEmpty) return;
    lines.add(lineTokens.join(' '));
    lineTokens = <String>[];
  }

  for (final rawItem in items) {
    if (rawItem == null) continue;
    final item = rawItem as JSObject;
    final strAny = item['str'];
    if (strAny == null) continue;
    final token = (strAny as JSString).toDart.trim();
    if (token.isEmpty) continue;

    final y = _pdfItemY(item);
    if (lineY != null && y != null && (y - lineY).abs() > _pdfLineYTolerance) {
      flushLine();
      lineY = y;
    } else {
      lineY ??= y;
    }
    lineTokens.add(token);

    final hasEolAny = item['hasEOL'];
    if (hasEolAny != null && (hasEolAny as JSBoolean).toDart) {
      flushLine();
      lineY = null;
    }
  }
  flushLine();
  return lines.join('\n');
}

double? _pdfItemY(JSObject item) {
  final transform = item['transform'];
  if (transform == null) return null;
  final values = (transform as JSArray<JSAny?>).toDart;
  if (values.length < 6) return null;
  final y = values[5];
  return y == null ? null : (y as JSNumber).toDartDouble;
}

Future<String> _ocrPdfPage(_TesseractSession session, JSObject page) async {
  final baseViewport = page.callMethod<JSObject>(
    'getViewport'.toJS,
    <String, Object?>{'scale': 1.0}.jsify() as JSObject,
  );
  final baseWidth = (baseViewport['width'] as JSNumber).toDartDouble;
  final baseHeight = (baseViewport['height'] as JSNumber).toDartDouble;
  final longestSide = math.max(baseWidth, baseHeight);
  var scale = _targetPdfRenderScale;
  if (longestSide > 0 && longestSide * scale > _maxPdfRenderDimension) {
    scale = _maxPdfRenderDimension / longestSide;
  }
  final viewport = page.callMethod<JSObject>(
    'getViewport'.toJS,
    <String, Object?>{'scale': scale}.jsify() as JSObject,
  );
  final width = math.max(
    1,
    (viewport['width'] as JSNumber).toDartDouble.ceil(),
  );
  final height = math.max(
    1,
    (viewport['height'] as JSNumber).toDartDouble.ceil(),
  );

  final canvas = web.HTMLCanvasElement()
    ..width = width
    ..height = height;
  final context = canvas.getContext('2d') as web.CanvasRenderingContext2D?;
  if (context == null) {
    throw StateError('Unable to acquire a 2D canvas for PDF OCR.');
  }
  // Scanned pages often rely on a transparent background; paint white so
  // Tesseract does not interpret transparent pixels as black.
  context
    ..fillStyle = '#FFFFFF'.toJS
    ..fillRect(0, 0, width, height);

  final renderTask = page.callMethod<JSObject>(
    'render'.toJS,
    <String, Object?>{
          'canvasContext': context,
          'viewport': viewport,
        }.jsify()
        as JSObject,
  );
  await _awaitPromise(renderTask['promise']);
  return session.recognizeCanvas(canvas);
}
