import 'dart:convert';
import 'dart:io';
import 'package:invoiceflow_sovereign_client/invoiceflow_sovereign_client.dart';

/// Exports a signed invoice evidence bundle, verifies it, then verifies a
/// one-character tampered copy. Requires INVOICE_TOKEN and optionally
/// INVOICE_ID (defaults to 8) and SERVER_URL.
Future<void> main() async {
  final base = Platform.environment['SERVER_URL'] ?? 'http://127.0.0.1:18090/';
  final token = Platform.environment['INVOICE_TOKEN'];
  if (token == null || token.trim().isEmpty) {
    stderr.writeln('Set INVOICE_TOKEN to a workspace session token.');
    exitCode = 64;
    return;
  }
  final invoiceId = int.tryParse(Platform.environment['INVOICE_ID'] ?? '8') ?? 8;
  final client = Client(base);
  try {
    final exp = jsonDecode(await client.export.exportInvoiceBundle(token, invoiceId)) as Map<String, dynamic>;
    final json = jsonEncode(exp['bundle']);
    await File('/tmp/invoice${invoiceId}_bundle.json').writeAsString(json);
    final bundle = exp['bundle'] as Map<String, dynamic>;
    final entries = bundle['audit_entries'] as List;
    final tampered = Map<String, dynamic>.from(bundle);
    final copy = List<dynamic>.from(entries);
    final idx = copy.length > 3 ? 3 : copy.length - 1;
    final e = Map<String, dynamic>.from(copy[idx] as Map);
    e['reasoning'] = '${e['reasoning']}X';
    copy[idx] = e;
    tampered['audit_entries'] = copy;
    final tamperedJson = jsonEncode(tampered);
    await File('/tmp/invoice${invoiceId}_tampered.json').writeAsString(tamperedJson);
    final verify = jsonDecode(await client.export.verifyBundle(token, json));
    final verifyTampered = jsonDecode(await client.export.verifyBundle(token, tamperedJson));
    print('fresh export id=${exp['export_id']} file=${exp['file_name']}');
    print('verify good: valid=${verify['valid']} checks=${verify['checks']}');
    print('verify tampered: valid=${verifyTampered['valid']} broken=${verifyTampered['broken_entry_ref']}');
  } finally {
    client.close();
  }
}
