import 'dart:convert';
import 'dart:io';

import 'package:invoiceflow_sovereign_server/src/security/bundle.dart';

/// Offline evidence bundle verifier CLI (no network, no Serverpod runtime).
/// Usage:
///   dart run tools/verify_bundle.dart <bundle.json> [--decrypt <kem-privkey.json>]
Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln(
        'Usage: dart run tools/verify_bundle.dart <bundle.json> [--decrypt <kem-privkey.json>]');
    exitCode = 2;
    return;
  }
  final path = args.first;
  String? decryptPath;
  final di = args.indexOf('--decrypt');
  if (di >= 0 && di + 1 < args.length) decryptPath = args[di + 1];

  String bundleJson;
  try {
    bundleJson = await File(path).readAsString();
  } catch (e) {
    print('FAIL: cannot read bundle: $e');
    exitCode = 1;
    return;
  }

  final report = verifyEvidenceBundle(bundleJson);
  if (!report.valid) {
    print('FAIL: evidence bundle verification failed');
    print('checks: ${jsonEncode(report.checks)}');
    if (report.brokenEntryRef != null) {
      print('broken_entry_ref: seq=${report.brokenEntryRef}');
    }
    for (final e in report.errors) {
      print('error: $e');
    }
    exitCode = 1;
    return;
  }

  print('PASS: evidence bundle verified offline');
  print('checks: ${jsonEncode(report.checks)}');
  if (decryptPath != null) {
    try {
      final bundle =
          jsonDecode(bundleJson) as Map<String, dynamic>;
      final priv = jsonDecode(await File(decryptPath).readAsString());
      final privMap = Map<String, dynamic>.from(priv as Map);
      final key = privMap['private'] is Map
          ? Map<String, dynamic>.from(privMap['private'] as Map)
          : privMap;
      final decrypted = decryptBundleArtifacts(bundle, key);
      print('decrypted_artifacts: ${decrypted.length}');
      for (final a in decrypted) {
        print('  ${a['kind']} ${a['fileName']}: ${(a['plaintext_base64'] as String).length} b64 chars');
      }
    } catch (e) {
      print('DECRYPT FAILED: $e');
      exitCode = 1;
    }
  }
  exitCode = 0;
}
