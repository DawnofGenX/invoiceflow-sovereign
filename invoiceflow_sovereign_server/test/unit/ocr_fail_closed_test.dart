import 'package:serverpod/serverpod.dart';
import 'package:invoiceflow_sovereign_server/src/generated/protocol.dart';
import 'package:invoiceflow_sovereign_server/src/engine/engine_types.dart';
import 'package:invoiceflow_sovereign_server/src/engine/pipeline.dart';
import 'package:invoiceflow_sovereign_server/src/services/serialization.dart';
import 'package:test/test.dart';

void main() {
  group('OCR failure fail-closed path', () {
    test('empty OCR text becomes needs_review with local_engine_unavailable', () {
      final out = runDeterministicPipeline(
        const EngineInput(
          fileName: 'scan_failed_ocr.pdf',
          rawText: '',
        ),
      );
      expect(out.status, 'needs_review');
      expect(out.documentType, 'scanned_image');
      expect(
        out.issues.any((i) => i.ruleFired == 'local_engine_unavailable'),
        isTrue,
      );
      expect(out.traces.any((t) => t.ruleFired == 'local_engine_unavailable'), isTrue);
    });

    test('partial OCR text still fails closed on missing required fields', () {
      final out = runDeterministicPipeline(
        const EngineInput(
          fileName: 'scan_partial.png',
          rawText: 'INVOICE\nVendor: Meridian Components\n',
        ),
      );
      expect(out.status, 'needs_review');
      expect(out.issues, isNotEmpty);
      expect(out.parsed.vendorName, 'Meridian Components');
    });

    test('OCR text from a JPG filename parses through the invoice pipeline', () {
      final out = runDeterministicPipeline(
        const EngineInput(
          fileName: 'sample_scanned_invoice.jpg',
          rawText: '''
INVOICE
Vendor: Meridian Components
Invoice Number: INV-DEMO-336
Invoice Date: 2026-12-22
Currency: USD
PO Number: PO-9106
Amount: \$333.00
Bank Name: First National Bank
Bank Account: 1234567890
Line Item: Widget A | Qty: 1 | Unit Price: \$333.00 | Total: \$333.00
''',
        ),
      );
      expect(out.documentType, 'invoice');
      expect(out.parsed.invoiceNumber, 'INV-DEMO-336');
      expect(out.parsed.vendorName, 'Meridian Components');
      expect(out.parsed.poNumber, 'PO-9106');
      expect(out.parsed.amountCents, 33300);
      expect(out.status, isNot('scanned_image'));
    });
  });

  group('workspace-role serialization', () {
    test('role tokens map to AppRole and back', () {
      expect(roleToken(roleFromToken('operator')), 'operator');
      expect(roleToken(roleFromToken('manager')), 'manager');
      expect(roleToken(roleFromToken('finance_manager')), 'manager');
      expect(roleToken(roleFromToken('auditor')), 'auditor');
    });

    test('unknown workspace role token is rejected', () {
      expect(() => roleFromToken('owner'), throwsA(isA<ApiException>()));
    });
  });
}
