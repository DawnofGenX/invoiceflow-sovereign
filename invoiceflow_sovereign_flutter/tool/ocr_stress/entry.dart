import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:invoiceflow_sovereign/web_ocr.dart';

void main() {
  globalContext['stressOcr'] = ((JSString filename, JSUint8Array bytes) {
    return extractDocumentText(bytes.toDart, filename.toDart)
        .then<JSString>((text) => text.toJS)
        .catchError((Object e) => throw StateError('$e'))
        .toJS;
  }).toJS;

  globalContext['stressOcrWithLayout'] =
      ((JSString filename, JSUint8Array bytes) {
        return extractDocumentWithLayout(bytes.toDart, filename.toDart)
            .then<JSObject>(
              (res) =>
                  <String, Object?>{
                        'text': res.text,
                        'engine': res.engine,
                        'layoutJson': res.layoutJson,
                        'layoutOmittedForSize': res.layoutOmittedForSize,
                      }.jsify()
                      as JSObject,
            )
            .catchError((Object e) => throw StateError('$e'))
            .toJS;
      }).toJS;
}
