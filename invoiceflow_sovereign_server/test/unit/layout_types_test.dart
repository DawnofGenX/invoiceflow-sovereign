import 'dart:convert';

import 'package:invoiceflow_sovereign_server/src/engine/engine_types.dart';
import 'package:test/test.dart';

void main() {
  test('LayoutDocument.tryParse decodes compact multi-page PDF+OCR payload', () {
    final payload = jsonEncode({
      'v': 1,
      'engine': 'pdfjs-3.11.174+tesseract-5.1.1',
      'pages': [
        {
          'p': 1,
          'w': 612,
          'h': 792,
          'src': 'pdf',
          'unit': 'word',
          'toks': [
            ['INVOICE', 700, 50, 120, 24, 100],
            ['INV-42', 1200, -5, 0, 1500, 150],
          ],
        },
        {
          'p': 2,
          'w': 595,
          'h': 841,
          'src': 'ocr',
          'unit': 'word',
          'toks': [
            ['TOTAL', 600, 800, 80, 18, 94],
            ['   ', 10, 10, 10, 10, 99],
          ],
        },
      ],
    });

    final doc = LayoutDocument.tryParse(payload);
    expect(doc, isNotNull);
    expect(doc!.version, 1);
    expect(doc.engine, 'pdfjs-3.11.174+tesseract-5.1.1');
    expect(doc.pages.length, 2);
    expect(doc.totalTokens, 3);
    expect(doc.pageSources, ['pdf', 'ocr']);

    final clamped = doc.pages[0].tokens[1];
    expect(clamped.x, 1000);
    expect(clamped.y, 0);
    expect(clamped.w, 1);
    expect(clamped.h, 1000);
    expect(clamped.conf, 100);

    final summary = doc.summaryDiagnostics();
    expect(summary['page_count'], 2);
    expect(summary['token_count'], 3);
    expect(summary['page_sources'], ['pdf', 'ocr']);
    expect(summary['page_units'], ['word', 'word']);
  });

  test('LayoutDocument.tryParse returns null on null, malformed, or unsupported payloads', () {
    expect(LayoutDocument.tryParse(null), isNull);
    expect(LayoutDocument.tryParse(''), isNull);
    expect(LayoutDocument.tryParse('{not json'), isNull);
    expect(LayoutDocument.tryParse('[]'), isNull);
    expect(LayoutDocument.tryParse('{"v":2,"pages":[]}'), isNull);
    expect(LayoutDocument.tryParse('{"v":1,"pages":"bad"}'), isNull);
  });

  test('EngineInput and ParsedInvoice remain backward compatible without layout', () {
    const input = EngineInput(fileName: 'legacy.txt', rawText: 'hello');
    expect(input.layout, isNull);
    final parsed = ParsedInvoice();
    expect(parsed.fieldProvenance, isEmpty);
  });
}
