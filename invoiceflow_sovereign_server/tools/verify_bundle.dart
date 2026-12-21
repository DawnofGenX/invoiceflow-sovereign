import 'dart:convert';
import 'dart:io';

import 'package:invoiceflow_sovereign_server/src/security/bundle.dart';
import 'package:invoiceflow_sovereign_server/src/security/crypto_primitives.dart';

/// Offline evidence bundle verifier CLI (no network, no Serverpod runtime).
///
/// Trust anchor is REQUIRED so a bundle cannot vouch for itself by embedding an
/// attacker-generated public key:
///   dart run tools/verify_bundle.dart <bundle.json> \
///       --expected-fp <64-hex signing key fingerprint> \
///       [--decrypt <kem-privkey.json>]
/// or:
///   dart run tools/verify_bundle.dart <bundle.json> \
///       --trusted-key <signing-public-key.json> [--decrypt ...]
Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln(
        'Usage: dart run tools/verify_bundle.dart <bundle.json> '
        '(--expected-fp <hex> | --trusted-key <pubkey.json>) [--decrypt <kem-privkey.json>]');
    exitCode = 2;
    return;
  }
  final path = args.first;
  String? expectedFp;
  String? trustedKeyPath;
  String? decryptPath;
  for (var i = 1; i < args.length; i++) {
    if (args[i] == '--expected-fp' && i + 1 < args.length) {
      expectedFp = args[++i].trim().toLowerCase();
    } else if (args[i] == '--trusted-key' && i + 1 < args.length) {
      trustedKeyPath = args[++i];
    } else if (args[i] == '--decrypt' && i + 1 < args.length) {
      decryptPath = args[++i];
    }
  }

  if (expectedFp == null && trustedKeyPath != null) {
    try {
      final raw = jsonDecode(await File(trustedKeyPath).readAsString());
      Map<String, dynamic>? pub;
      if (raw is Map) {
        final m = Map<String, dynamic>.from(raw);
        if (m['public'] is Map) {
          pub = Map<String, dynamic>.from(m['public'] as Map);
        } else if (m['public_key'] is Map) {
          pub = Map<String, dynamic>.from(m['public_key'] as Map);
        } else if (m['signing'] is Map &&
            (m['signing'] as Map)['public_key'] is Map) {
          pub = Map<String, dynamic>.from(
              (m['signing'] as Map)['public_key'] as Map);
        } else if (m['alg'] != null) {
          pub = m;
        }
      }
      if (pub == null) {
        throw const FormatException('Unrecognized public key file shape');
      }
      expectedFp = signingKeyFingerprint(pub);
    } catch (e) {
      print('FAIL: cannot load trusted key: $e');
      exitCode = 2;
      return;
    }
  }
  if (expectedFp == null || expectedFp.isEmpty) {
    print(
        'FAIL: trusted signing-key fingerprint required (--expected-fp <hex> or --trusted-key <pubkey.json>). '
        'Verification refuses to trust a key embedded inside the untrusted bundle.');
    exitCode = 2;
    return;
  }

  String bundleJson;
  try {
    bundleJson = await File(path).readAsString();
  } catch (e) {
    print('FAIL: cannot read bundle: $e');
    exitCode = 1;
    return;
  }

  final report = verifyEvidenceBundle(
    bundleJson,
    expectedSigningKeyFingerprint: expectedFp,
  );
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
  print('trusted_signing_key_fingerprint: $expectedFp');
  if (decryptPath != null) {
    try {
      final bundle = jsonDecode(bundleJson) as Map<String, dynamic>;
      final priv = jsonDecode(await File(decryptPath).readAsString());
      final privMap = Map<String, dynamic>.from(priv as Map);
      final key = privMap['private'] is Map
          ? Map<String, dynamic>.from(privMap['private'] as Map)
          : privMap;
      final decrypted = decryptBundleArtifacts(bundle, key);
      print('decrypted_artifacts: ${decrypted.length}');
      for (final a in decrypted) {
        print(
            '  ${a['kind']} ${a['fileName']}: ${(a['plaintext_base64'] as String).length} b64 chars');
      }
    } catch (e) {
      print('DECRYPT FAILED: $e');
      exitCode = 1;
    }
  }
  exitCode = 0;
}
