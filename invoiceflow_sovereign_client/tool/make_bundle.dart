import 'dart:convert';
import 'dart:io';
import 'package:invoiceflow_sovereign_client/invoiceflow_sovereign_client.dart';

Future<void> main() async {
  final client = Client('http://127.0.0.1:18090/');
  try {
    final auth = jsonDecode(await client.appAuth.demoLogin('auditor')) as Map<String, dynamic>;
    final token = auth['token'] as String;
    final exp = jsonDecode(await client.export.exportInvoiceBundle(token, 8)) as Map<String, dynamic>;
    final json = jsonEncode(exp['bundle']);
    await File('/tmp/invoice8_bundle.json').writeAsString(json);
    final tampered = StringBuffer();
    final bundle = exp['bundle'] as Map<String, dynamic>;
    final entries = bundle['audit_entries'] as List;
    final e3 = Map<String, dynamic>.from(entries[3] as Map);
    e3['reasoning'] = '${e3['reasoning']}X';
    entries[3] = e3;
    await File('/tmp/invoice8_tampered.json').writeAsString(jsonEncode(bundle));
    final verify = jsonDecode(await client.export.verifyBundle(token, json));
    final verifyTampered = jsonDecode(await client.export.verifyBundle(token, jsonEncode(bundle)));
    print('fresh export id=${exp['export_id']} file=${exp['file_name']}');
    print('verify good: valid=${verify['valid']} checks=${verify['checks']}');
    print('verify tampered: valid=${verifyTampered['valid']} broken=${verifyTampered['broken_entry_ref']}');
  } finally {
    client.close();
  }
}
