import 'dart:convert';
import 'dart:io';
import 'package:invoiceflow_sovereign_client/invoiceflow_sovereign_client.dart';

Future<void> main() async {
  final client = Client('http://127.0.0.1:18090/');
  try {
    final health = jsonDecode(await client.appAuth.health());
    print('health ok=${health['ok']} engine=${health['engine_id']} head=${health['ledger_head']}');
    final op = jsonDecode(await client.appAuth.demoLogin('operator'));
    final opToken = op['token'] as String;
    print('operator login role=${op['user']['role']} tokenLen=${opToken.length}');
    final mgr = jsonDecode(await client.appAuth.demoLogin('manager'));
    final mgrToken = mgr['token'] as String;
    final aud = jsonDecode(await client.appAuth.demoLogin('auditor'));
    final audToken = aud['token'] as String;
    print('manager login role=${mgr['user']['role']}; auditor role=${aud['user']['role']}');

    final metrics = jsonDecode(await client.audit.metrics(opToken));
    print('metrics: $metrics');

    // RBAC: auditor cannot ingest demo
    try {
      await client.invoice.ingestDemo(audToken, 'clean_240');
      print('RBAC FAIL: auditor ingested');
    } catch (e) {
      print('RBAC OK: auditor blocked (${e.toString().split('\n').first})');
    }

    // Read invoice 8 (bank swap) detail
    final detail = jsonDecode(await client.invoice.getInvoice(opToken, 8));
    final inv = detail['invoice'];
    print('invoice8 ${inv['invoice_number']} status=${inv['status']} issues=${(detail['issues'] as List).map((e) => e['rule_fired'] ?? e['ruleFired']).toList()}');
    print('invoice8 entries=${(detail['audit_entries'] as List).length} attestationEngine=${detail['attestation']['engine_id']} airgap=${detail['attestation']['air_gapped_profile']}');

    // Manager approves admin invoice (id 6)
    final approved = jsonDecode(await client.invoice.approve(mgrToken, 6));
    print('approve id6 status=${approved['invoice']['status']}');
    // Operator cannot approve
    try {
      await client.invoice.approve(opToken, 7);
      print('RBAC FAIL: operator approved');
    } catch (e) {
      print('RBAC OK: operator approve blocked');
    }

    // Manager waives prompt-injection invoice (id 9) with reason
    final waived = jsonDecode(await client.invoice.waive(mgrToken, 9, 'Verified legitimate vendor footnote; no hidden instruction present.'));
    print('waive id9 status=${waived['invoice']['status']}');
    final waivedEntries = (waived['audit_entries'] as List).map((e) => e['rule_fired'] ?? e['ruleFired']).where((e) => e != null).toList();
    print('waive id9 has prompt_injection_waived=${waivedEntries.contains('prompt_injection_waived')} override=${waivedEntries.contains('human_override')}');

    // Verify ledger chain
    final verify = jsonDecode(await client.audit.verifyLedger(audToken));
    print('verifyLedger ok=${verify['ok']} head=${verify['head_seq']} checkpointOk=${verify['checkpoint_ok']} broken=${verify['broken_entry_ref']}');

    // Export invoice bundle (id 8) and verify via endpoint + save for CLI
    final exp = jsonDecode(await client.export.exportInvoiceBundle(audToken, 8));
    final bundle = exp['bundle'];
    final bundleJson = jsonEncode(bundle);
    await File('/tmp/invoice8_bundle.json').writeAsString(bundleJson);
    final v = jsonDecode(await client.export.verifyBundle(audToken, bundleJson));
    print('verifyBundle valid=${v['valid']} checks=${v['checks']}');
    // tamper one char in reasoning of 3rd entry
    final tamperedMap = Map<String, dynamic>.from(jsonDecode(bundleJson) as Map);
    final entries = tamperedMap['audit_entries'] as List;
    final e2 = Map<String, dynamic>.from(entries[2] as Map);
    e2['reasoning'] = '${e2['reasoning']}X';
    entries[2] = e2;
    final tampered = jsonEncode(tamperedMap);
    final v2 = jsonDecode(await client.export.verifyBundle(audToken, tampered));
    print('verifyBundle tampered valid=${v2['valid']} broken=${v2['broken_entry_ref']} (expected false)');
    final att = jsonDecode(await client.attestation.getAttestation(audToken, invoiceId: 8));
    print('attestation external_ai_calls=${att['external_ai_calls']} hosting=${att['hosting']} airgap=${att['air_gapped_profile']} tls=${att['transport_tls']}');

    // Keys
    final keys = jsonDecode(await client.export.getPublicKeys(audToken));
    print('keys signing=${keys['signing']['fingerprint'].substring(0,12)} kem=${keys['kem']['fingerprint'].substring(0,12)}');

    // New ingest demo via operator to prove live processing & chain append
    final before = (jsonDecode(await client.audit.verifyLedger(audToken)))['head_seq'];
    final ing = jsonDecode(await client.invoice.ingestDemo(opToken, 'clean_240'));
    final after = (jsonDecode(await client.audit.verifyLedger(audToken)))['head_seq'];
    print('ingestDemo ok id=${ing['invoice']['id']} status=${ing['invoice']['status']} head $before -> $after');
  } finally {
    client.close();
  }
}
