# Vendored browser OCR / PDF runtime

Everything in this directory is served locally by the Flutter web app; no CDN
or external network request is made at runtime. Files are loaded only when
`extractDocumentText` in `lib/web_ocr.dart` needs them (PDF.js for PDFs,
Tesseract.js only when a page/image must actually be OCR'd).

## Files and versions

| Asset | Package / version | Size |
| --- | --- | --- |
| `tesseract/tesseract.min.js` | `tesseract.js@5.1.1` (`dist/tesseract.min.js`) | 66,695 B |
| `tesseract/worker.min.js` | `tesseract.js@5.1.1` (`dist/worker.min.js`) | 123,724 B |
| `tesseract/tesseract-core-simd-lstm.wasm.js` | `tesseract.js-core@5.1.1` | 3,938,657 B |
| `tessdata/eng.traineddata.gz` | `@tesseract.js-data/eng@1.0.0` (`4.0.0_best_int`) | 2,952,873 B |
| `pdfjs/pdf.min.js` | `pdfjs-dist@3.11.174` (`build/pdf.min.js`) | 320,004 B |
| `pdfjs/pdf.worker.min.js` | `pdfjs-dist@3.11.174` (`build/pdf.worker.min.js`) | 1,087,212 B |
| `pdfjs/standard_fonts/` | `pdfjs-dist@3.11.174` (16 files) | ~800 KB |

Total bundled payload: 9,269,471 B (~9.3 MB). `LICENSES/` holds upstream
license texts for redistribution and is intentionally not declared in
`pubspec.yaml` (not shipped to browsers).

SHA-256 checksums:

```
a8e29918d098b2b06e1012bdaeffb4aec0445c5d5654709023e0bd1f442a80e8  tesseract/tesseract.min.js
aca1229639fc9907d86f96e825955a2b7c5716d17f3bc3acd71f9c7ab66181fc  tesseract/worker.min.js
ce20eda9533cbed1e6c2b4276fbae1e0adc61b6754b5513084be601787b457cf  tesseract/tesseract-core-simd-lstm.wasm.js
45b4cb346724ac1774f1c36f42f182b887bcdb28ebe63e6fff90ac41f3fcff91  tessdata/eng.traineddata.gz
5b5799e6f8c680663207ac5b42ee14eed2a406fa7af48f50c154f0c0b1566946  pdfjs/pdf.min.js
feabdf309770ed24bba31a5467836cdc8cf639c705af27d52b585b041bb8527b  pdfjs/pdf.worker.min.js
```

## Serving path

Flutter web serves files declared in `pubspec.yaml` under
`assets/assets/ocr/...` relative to the document's `<base href>`
(e.g. `https://host/app/assets/assets/ocr/pdfjs/pdf.min.js` for a sub-path
deployment). `lib/src/ocr/web_ocr_engine.dart` resolves all script, worker,
core, language and standard-font URLs from `document.baseURI`.

## Notes

- Tesseract.js uses the single SIMD + LSTM WebAssembly core to keep the payload
  small; browsers must support WebAssembly SIMD (Chrome/Edge 91+, Firefox 89+,
  Safari 16.4+). English (`eng`) is the only traineddata bundled.
- Tesseract.js runs on the CPU in a Web Worker. PDF.js renders scanned PDF
  pages to an in-memory canvas at up to 2400 px on the longest side.
