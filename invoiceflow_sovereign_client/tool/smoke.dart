import 'dart:convert';
import 'dart:io';
import 'package:invoiceflow_sovereign_client/invoiceflow_sovereign_client.dart';

/// Authenticated RPC smoke check.
/// Set INVOICE_TOKEN to a workspace session token from a signed-in app
/// (or use the live app for full browser verification).
Future<void> main() async {
  final base = Platform.environment['SERVER_URL'] ?? 'http://127.0.0.1:18090/';
  final token = Platform.environment['INVOICE_TOKEN'];
  final client = Client(base);
  try {
    final health = jsonDecode(await client.appAuth.health());
    print('health ok=${health['ok']} engine=${health['engine_id']} head=${health['ledger_head']}');
    if (token == null || token.trim().isEmpty) {
      print('Set INVOICE_TOKEN to run authenticated checks.');
      return;
    }
    final metrics = jsonDecode(await client.audit.metrics(token));
    print('metrics: $metrics');
    final invoices = jsonDecode(await client.invoice.listInvoices(token)) as List;
    print('invoices=${invoices.length}');
    final verify = jsonDecode(await client.audit.verifyLedger(token));
    print('verifyLedger ok=${verify['ok']} head=${verify['head_seq']} checkpointOk=${verify['checkpoint_ok']} broken=${verify['broken_entry_ref']}');
    final keys = jsonDecode(await client.export.getPublicKeys(token));
    print('keys signing=${keys['signing']['fingerprint'].substring(0, 12)} kem=${keys['kem']['fingerprint'].substring(0, 12)}');
    final att = jsonDecode(await client.attestation.getAttestation(token));
    print('attestation external_ai_calls=${att['external_ai_calls']} hosting=${att['hosting']} airgap=${att['air_gapped_profile']} tls=${att['transport_tls']}');
  } finally {
    client.close();
  }
}
