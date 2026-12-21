import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Triggers a browser download for a text payload (JSON evidence bundles).
void downloadTextFile(
  String filename,
  String content, {
  String mime = 'application/json',
}) {
  final blob = web.Blob(
    [content.toJS].toJS,
    web.BlobPropertyBag(type: mime),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = filename
    ..style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
}
