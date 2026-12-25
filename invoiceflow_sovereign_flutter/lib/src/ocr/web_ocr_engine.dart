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
const int _maxOcrPrepDimension = 2400;
const double _imageUpscaleMaxFactor = 2.5;
const int _ocrBorderPadPx = 24;
const String _ocrEngineId = 'pdfjs-3.11.174+tesseract-5.1.1-psm11';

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
            'tsv': true,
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
    final workerObj = worker as JSObject;
    // Sparse-text mode avoids merging adjacent circular logos into header lines;
    // Serverpod's 2D SpatialLayout reconstructs rows/columns from TSV boxes.
    await _awaitPromise(
      workerObj.callMethod<JSAny?>(
        'setParameters'.toJS,
        <String, Object?>{'tessedit_pageseg_mode': '11'}.jsify() as JSObject,
      ),
    );
    return _TesseractSession(workerObj);
  }

  Future<({String text, String tsv})> recognizeCanvas(
    web.HTMLCanvasElement canvas,
  ) => _recognize(canvas);

  Future<({String text, String tsv})> _recognize(JSObject image) async {
    final result = await _awaitPromise(
      _worker.callMethod<JSAny?>(
        'recognize'.toJS,
        image,
        _recognizeOptions,
        _recognizeOutput,
      ),
    );
    final data = (result as JSObject)['data'] as JSObject?;
    if (data == null) return (text: '', tsv: '');
    final text = (data['text'] as JSString?)?.toDart ?? '';
    final tsv = (data['tsv'] as JSString?)?.toDart ?? '';
    return (text: text, tsv: tsv);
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

/// Applies non-destructive luminance grayscale + gentle 1%–99% histogram
/// contrast stretch (no hard binarization) to an OCR canvas in place.
void _applyGrayscaleContrastStretch(
  web.CanvasRenderingContext2D context,
  int width,
  int height,
) {
  final imageData = context.getImageData(0, 0, width, height);
  final data = imageData.data.toDart;
  final total = width * height;
  final gray = Uint8List(total);
  final hist = Uint32List(256);

  var p = 0;
  for (var i = 0; i < total; i++) {
    final lum = (0.299 * data[p] + 0.587 * data[p + 1] + 0.114 * data[p + 2])
        .round()
        .clamp(0, 255);
    gray[i] = lum;
    hist[lum]++;
    p += 4;
  }

  final loTarget = (total * 0.01).floor();
  final hiTarget = (total * 0.99).floor();
  var acc = 0;
  var lo = 0;
  for (var v = 0; v < 256; v++) {
    acc += hist[v];
    if (acc >= loTarget) {
      lo = v;
      break;
    }
  }
  acc = 0;
  var hi = 255;
  for (var v = 255; v >= 0; v--) {
    acc += hist[v];
    if (total - acc <= hiTarget) {
      hi = v;
      break;
    }
  }

  final span = math.max(32, hi - lo);
  final invSpan = 255.0 / span;
  p = 0;
  for (var i = 0; i < total; i++) {
    final v = ((gray[i] - lo) * invSpan).round().clamp(0, 255);
    data[p] = v;
    data[p + 1] = v;
    data[p + 2] = v;
    data[p + 3] = 255;
    p += 4;
  }
  context.putImageData(imageData, 0, 0);
}

({web.HTMLCanvasElement canvas, int contentWidth, int contentHeight})
_prepareCanvasForOcr(
  JSObject source,
  int srcWidth,
  int srcHeight, {
  required double maxScale,
}) {
  final longest = math.max(1, math.max(srcWidth, srcHeight));
  final scale = math.min(_maxOcrPrepDimension / longest, maxScale);
  final dw = math.max(1, (srcWidth * scale).round());
  final dh = math.max(1, (srcHeight * scale).round());
  final cw = dw + _ocrBorderPadPx * 2;
  final ch = dh + _ocrBorderPadPx * 2;
  final canvas = web.HTMLCanvasElement()
    ..width = cw
    ..height = ch;
  final context = canvas.getContext(
    '2d',
    <String, Object?>{'willReadFrequently': true}.jsify() as JSObject,
  ) as web.CanvasRenderingContext2D?;
  if (context == null) {
    throw StateError('Unable to acquire a 2D canvas for OCR preprocessing.');
  }
  context
    ..fillStyle = '#FFFFFF'.toJS
    ..fillRect(0, 0, cw, ch)
    ..imageSmoothingEnabled = true
    ..imageSmoothingQuality = 'high';
  (context as JSObject).callMethodVarArgs<JSAny?>(
    'drawImage'.toJS,
    <JSAny?>[
      source,
      _ocrBorderPadPx.toJS,
      _ocrBorderPadPx.toJS,
      dw.toJS,
      dh.toJS,
    ],
  );
  _applyGrayscaleContrastStretch(context, cw, ch);
  return (canvas: canvas, contentWidth: dw, contentHeight: dh);
}

Future<OcrExtractionResult> extractDocumentFromImage(
  Uint8List bytes,
  String filename,
) async {
  final blob = web.Blob(
    <web.BlobPart>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: detectImageMimeType(bytes, filename)),
  );
  final JSObject bitmap;
  try {
    bitmap =
        await _awaitPromise(
              (web.window as JSObject).callMethod<JSAny?>(
                'createImageBitmap'.toJS,
                blob,
              ),
            )
            as JSObject;
  } catch (_) {
    throw StateError('Unreadable or corrupt image file.');
  }
  final srcWidth = (bitmap['width'] as JSNumber?)?.toDartInt ?? 0;
  final srcHeight = (bitmap['height'] as JSNumber?)?.toDartInt ?? 0;
  if (srcWidth <= 0 || srcHeight <= 0) {
    try {
      bitmap.callMethod<JSAny?>('close'.toJS);
    } catch (_) {}
    throw StateError('Unreadable or corrupt image file.');
  }

  web.HTMLCanvasElement? canvas;
  _TesseractSession? session;
  try {
    final prep = _prepareCanvasForOcr(
      bitmap,
      srcWidth,
      srcHeight,
      maxScale: _imageUpscaleMaxFactor,
    );
    canvas = prep.canvas;
    session = await _TesseractSession.create();
    final rec = await session.recognizeCanvas(canvas);
    final tokens = parseTesseractTsvToTokens(
      rec.tsv,
      contentWidth: prep.contentWidth,
      contentHeight: prep.contentHeight,
      pad: _ocrBorderPadPx,
    );
    final encoded = encodeOcrLayoutJson(
      engine: _ocrEngineId,
      pages: [
        OcrLayoutPage(
          pageNumber: 1,
          width: srcWidth,
          height: srcHeight,
          source: 'ocr',
          unit: 'word',
          tokens: tokens,
        ),
      ],
    );
    return OcrExtractionResult(
      text: rec.text.trim(),
      engine: _ocrEngineId,
      layoutJson: encoded.layoutJson,
      layoutOmittedForSize: encoded.omittedForSize,
    );
  } finally {
    if (canvas != null) {
      canvas.width = 0;
      canvas.height = 0;
    }
    try {
      bitmap.callMethod<JSAny?>('close'.toJS);
    } catch (_) {}
    await session?.terminate();
  }
}

Future<String> extractTextFromImage(Uint8List bytes, String filename) async =>
    (await extractDocumentFromImage(bytes, filename)).text;

Future<OcrExtractionResult> extractDocumentFromPdf(Uint8List bytes) async {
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
    final layoutPages = <OcrLayoutPage>[];
    for (var pageNumber = 1; pageNumber <= pageCount; pageNumber++) {
      final page =
          await _awaitPromise(
                pdfDocument.callMethod<JSAny?>(
                  'getPage'.toJS,
                  pageNumber.toJS,
                ),
              )
              as JSObject;
      final baseViewport = page.callMethod<JSObject>(
        'getViewport'.toJS,
        <String, Object?>{'scale': 1.0}.jsify() as JSObject,
      );
      final baseWidth = (baseViewport['width'] as JSNumber).toDartDouble;
      final baseHeight = (baseViewport['height'] as JSNumber).toDartDouble;

      final spans = await _extractPdfPageSpans(page);
      final textLayer = reconstructPdfLines(spans);
      if (hasMeaningfulPdfPage(spans, textLayer)) {
        pageTexts.add(textLayer);
        layoutPages.add(
          OcrLayoutPage(
            pageNumber: pageNumber,
            width: baseWidth.round(),
            height: baseHeight.round(),
            source: 'pdf',
            unit: 'word',
            tokens: pdfSpansToLayoutTokens(spans, baseWidth, baseHeight),
          ),
        );
      } else {
        final session = ocr ??= await _TesseractSession.create();
        final ocrPage = await _ocrPdfPage(session, page, baseWidth, baseHeight);
        pageTexts.add(ocrPage.text);
        layoutPages.add(
          OcrLayoutPage(
            pageNumber: pageNumber,
            width: baseWidth.round(),
            height: baseHeight.round(),
            source: 'ocr',
            unit: 'word',
            tokens: ocrPage.tokens,
          ),
        );
      }
    }
    final encoded = encodeOcrLayoutJson(
      engine: _ocrEngineId,
      pages: layoutPages,
    );
    return OcrExtractionResult(
      text: joinOcrPages(pageTexts),
      engine: _ocrEngineId,
      layoutJson: encoded.layoutJson,
      layoutOmittedForSize: encoded.omittedForSize,
    );
  } finally {
    await ocr?.terminate();
    try {
      await _awaitPromise(loadingTask.callMethod<JSAny?>('destroy'.toJS));
    } catch (_) {
      // The loading task may already be destroyed after a failed open.
    }
  }
}

Future<String> extractTextFromPdf(Uint8List bytes) async =>
    (await extractDocumentFromPdf(bytes)).text;

Future<List<PdfTextSpan>> _extractPdfPageSpans(JSObject page) async {
  final content =
      await _awaitPromise(page.callMethod<JSAny?>('getTextContent'.toJS))
          as JSObject;
  final itemsAny = content['items'];
  if (itemsAny == null) return const [];
  final items = (itemsAny as JSArray<JSAny?>).toDart;

  final spans = <PdfTextSpan>[];
  for (final rawItem in items) {
    if (rawItem == null) continue;
    final item = rawItem as JSObject;
    final strAny = item['str'];
    if (strAny == null) continue;
    final token = (strAny as JSString).toDart.trim();
    if (token.isEmpty) continue;

    final geom = _pdfItemGeometry(item);
    final hasEolAny = item['hasEOL'];
    final hasEol = hasEolAny != null && (hasEolAny as JSBoolean).toDart;
    spans.add(
      PdfTextSpan(
        text: token,
        x: geom.$1,
        y: geom.$2,
        width: geom.$3,
        height: geom.$4,
        hasEol: hasEol,
      ),
    );
  }
  return spans;
}

(double, double, double, double) _pdfItemGeometry(JSObject item) {
  var x = 0.0;
  var y = 0.0;
  var scaleY = 10.0;
  final transform = item['transform'];
  if (transform != null) {
    final values = (transform as JSArray<JSAny?>).toDart;
    if (values.length >= 6) {
      x = (values[4] as JSNumber?)?.toDartDouble ?? 0.0;
      y = (values[5] as JSNumber?)?.toDartDouble ?? 0.0;
      scaleY = ((values[3] as JSNumber?)?.toDartDouble ?? 10.0).abs();
    }
  }
  final width = ((item['width'] as JSNumber?)?.toDartDouble ?? 0.0).abs();
  final rawHeight = ((item['height'] as JSNumber?)?.toDartDouble ?? 0.0).abs();
  final height = math.max(1.0, math.max(scaleY, rawHeight));
  return (x, y, width, height);
}

Future<({String text, List<OcrLayoutToken> tokens})> _ocrPdfPage(
  _TesseractSession session,
  JSObject page,
  double baseWidth,
  double baseHeight,
) async {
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
  web.HTMLCanvasElement? prepCanvas;
  try {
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

    final prep = _prepareCanvasForOcr(canvas, width, height, maxScale: 1.0);
    prepCanvas = prep.canvas;
    final rec = await session.recognizeCanvas(prepCanvas);
    return (
      text: rec.text.trim(),
      tokens: parseTesseractTsvToTokens(
        rec.tsv,
        contentWidth: prep.contentWidth,
        contentHeight: prep.contentHeight,
        pad: _ocrBorderPadPx,
      ),
    );
  } finally {
    if (prepCanvas != null) {
      prepCanvas.width = 0;
      prepCanvas.height = 0;
    }
    canvas.width = 0;
    canvas.height = 0;
  }
}
