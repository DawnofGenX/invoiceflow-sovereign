import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:invoiceflow_sovereign_server/src/security/attestation.dart';
import 'package:invoiceflow_sovereign_server/src/security/bundle.dart';
import 'package:invoiceflow_sovereign_server/src/security/canonical_json.dart';
import 'package:invoiceflow_sovereign_server/src/security/crypto_primitives.dart';
import 'package:invoiceflow_sovereign_server/src/security/ledger.dart';
import 'package:test/test.dart';

List<Map<String, dynamic>> buildChain(int n, {int invoiceId = 1}) {
  var prev = genesisPrevHash;
  final entries = <Map<String, dynamic>>[];
  for (var i = 1; i <= n; i++) {
    final e = materializeEntry({
      'seq': i,
      'invoiceId': invoiceId,
      'actor': 'operator@demo.invoiceflow.local',
      'actorRole': 'operator',
      'action': i == 1 ? 'prompt_injection_screen' : 'validation_check_$i',
      'reasoning': 'Deterministic step $i produced reasoning.',
      'confidence': 1.0,
      'ruleFired': i == 2 ? 'bank_detail_drift' : null,
      'inputSnapshot': jsonEncode({'i': i}),
      'outputSnapshot': jsonEncode({'ok': i != 2}),
      'durationMs': 0,
      'createdAt': '2026-12-19T12:00:0${i % 10}Z',
    }, prevHash: prev);
    entries.add(e);
    prev = e['entryHash'] as String;
  }
  return entries;
}

void main() {
  test('hybrid signature Ed25519 + ML-DSA-65 signs/verifies and fails on tamper', () {
    final kp = generateSigningKeyPair();
    final msg = Uint8List.fromList('invoice evidence payload'.codeUnits);
    final sig = signHybrid(kp['private'] as Map<String, dynamic>, msg, 'test-domain');
    expect(verifyHybrid(kp['public'] as Map<String, dynamic>, msg, 'test-domain', sig), isTrue);

    final tamperedMsg = Uint8List.fromList(msg)..[0] ^= 0x01;
    expect(verifyHybrid(kp['public'] as Map<String, dynamic>, tamperedMsg, 'test-domain', sig), isFalse);

    final badSig = Map<String, dynamic>.from(sig);
    final edBytes = unb64(badSig['ed25519'] as String)..[0] ^= 0x01;
    badSig['ed25519'] = b64(edBytes);
    expect(verifyHybrid(kp['public'] as Map<String, dynamic>, msg, 'test-domain', badSig), isFalse);
  });

  test('hybrid KEM X25519 + ML-KEM-768 wraps/unwraps DEK and detects tamper', () {
    final kp = generateKemKeyPair();
    final dek = randomBytes(32);
    final wrapped = wrapDek(dek, kp['public'] as Map<String, dynamic>);
    final unwrapped = unwrapDek(wrapped, kp['private'] as Map<String, dynamic>);
    expect(unwrapped, equals(dek));

    final tampered = Map<String, dynamic>.from(wrapped);
    final ct = unb64(tampered['sealed_dek'] as String)..[0] ^= 0x01;
    tampered['sealed_dek'] = b64(ct);
    expect(() => unwrapDek(tampered, kp['private'] as Map<String, dynamic>), throwsA(anything));
  });

  test('AES-256-GCM roundtrip + tamper detection', () {
    final dek = randomBytes(32);
    final pt = Uint8List.fromList(List.generate(1024, (i) => i & 0xff));
    final sealed = sealAesGcm(pt, dek, aad: 'header');
    expect(openAesGcm(sealed, dek, aad: 'header'), equals(pt));
    final bytes = unb64(sealed)..[20] ^= 0x01;
    expect(() => openAesGcm(b64(bytes), dek, aad: 'header'), throwsA(anything));
  });

  test('hash chain of 10 entries verifies; one-char mutation reports broken seq', () {
    final chain = buildChain(10);
    final ok = verifyChain(chain);
    expect(ok.ok, isTrue);
    expect(ok.headSeq, 10);

    // Mutate one character in entry 4 payload.
    final mutated = jsonDecode(jsonEncode(chain)) as List;
    (mutated[3] as Map)['reasoning'] =
        '${(mutated[3] as Map)['reasoning']}X';
    final report = verifyChain(mutated.map((e) => Map<String, dynamic>.from(e as Map)).toList());
    expect(report.ok, isFalse);
    expect(report.brokenSeq, 4);
    expect(report.brokenEntryRef, 'seq=4');
    expect(report.reason, contains('entryHash mismatch'));

    // Mutate hash directly in entry 7.
    final mutatedHash = jsonDecode(jsonEncode(chain)) as List;
    final h = (mutatedHash[6] as Map)['entryHash'] as String;
    (mutatedHash[6] as Map)['entryHash'] = '${h.substring(0, 63)}${h.endsWith('0') ? '1' : '0'}';
    final report2 = verifyChain(mutatedHash.map((e) => Map<String, dynamic>.from(e as Map)).toList());
    expect(report2.ok, isFalse);
    expect(report2.brokenSeq, 7);
  });

  test('checkpoint hybrid signature verifies and fails on tamper', () {
    final kp = generateSigningKeyPair();
    final cp = signCheckpoint(
      headSeq: 10,
      headEntryHash: 'a' * 64,
      scope: 'invoice:1',
      signedAt: DateTime.utc(2026, 12, 19),
      signingPrivateKey: kp['private'] as Map<String, dynamic>,
      signingPublicKey: kp['public'] as Map<String, dynamic>,
    );
    expect(verifyCheckpoint(cp), isTrue);
    final tampered = jsonDecode(jsonEncode(cp)) as Map<String, dynamic>;
    (tampered['body'] as Map)['headSeq'] = 11;
    expect(verifyCheckpoint(tampered), isFalse);
  });

  test('canonical JSON normalizes whole numbers across VM/web (1.0 == 1)', () {
    expect(canonicalJson({'confidence': 1.0, 'n': 2.0}), '{"confidence":1,"n":2}');
    expect(canonicalJson({'confidence': 1, 'n': 2}), '{"confidence":1,"n":2}');
    expect(canonicalJson({'confidence': 0.95}), '{"confidence":0.95}');
    // Simulate a browser JSON round-trip that turns 1.0 into 1: chain must verify.
    final chain = buildChain(4);
    final browserish = jsonDecode(jsonEncode(chain)) as List;
    for (final e in browserish) {
      final m = e as Map;
      if (m['confidence'] == 1) m['confidence'] = 1; // web int
    }
    final report = verifyChain(
      browserish.map((e) => Map<String, dynamic>.from(e as Map)).toList(),
    );
    expect(report.ok, isTrue, reason: report.reason ?? '');
  });

  test('forged self-embedded signing key is rejected by trusted fingerprint pin', () {
    final trusted = generateSigningKeyPair();
    final attacker = generateSigningKeyPair();
    final chain = buildChain(3);
    final trustedFp =
        signingKeyFingerprint(trusted['public'] as Map<String, dynamic>);
    final attackerFp =
        signingKeyFingerprint(attacker['public'] as Map<String, dynamic>);
    final att = buildAttestation(
      ledgerHeadSeq: 3,
      ledgerHeadHash: chain.last['entryHash'] as String,
      signingKeyFingerprint: attackerFp, // attacker self-declares their key
      kemKeyFingerprint: 'kem-fp',
    );
    final forged = buildSignedEvidenceBundle(
      scope: 'invoice',
      invoice: {'id': 1, 'invoice_number': 'INV-FORGED', 'status': 'approved'},
      auditEntries: chain,
      attestation: att,
      signingPublicKey: attacker['public'] as Map<String, dynamic>,
      signingPrivateKey: attacker['private'] as Map<String, dynamic>,
    );
    final forgedJson = jsonEncode(forged);
    // Verifier pinned to the trusted key must reject attacker-signed bundle.
    final rejected = verifyEvidenceBundle(
      forgedJson,
      expectedSigningKeyFingerprint: trustedFp,
    );
    expect(rejected.valid, isFalse);
    expect(rejected.checks['keys'], isFalse);
    expect(rejected.errors.any((e) => e.contains('trusted fingerprint')), isTrue);
    // Without any pinned fingerprint verification must fail closed.
    final noPin = verifyEvidenceBundle(forgedJson);
    expect(noPin.valid, isFalse);
    expect(noPin.checks['keys'], isFalse);
    // Even a self-consistent attacker bundle passes only if someone explicitly
    // pins the attacker fingerprint (proving why pinning matters).
    final pinnedToAttacker = verifyEvidenceBundle(
      forgedJson,
      expectedSigningKeyFingerprint: attackerFp,
    );
    expect(pinnedToAttacker.valid, isTrue, reason: pinnedToAttacker.errors.join('; '));
  });

  test('attestation is truthful: hosted demo not air-gapped, zero external AI calls', () {
    final att = buildAttestation(
      ledgerHeadSeq: 3,
      ledgerHeadHash: 'b' * 64,
      signingKeyFingerprint: 'sig-fp',
      kemKeyFingerprint: 'kem-fp',
    );
    expect(validateAttestation(att).ok, isTrue);
    expect(att['engine_id'], 'deterministic-rules-v1');
    expect(att['external_ai_calls'], 0);
    expect(att['local_ai_model'], isA<Map<String, dynamic>>());
    expect((att['local_ai_model'] as Map)['runtime'], 'pure-dart-cpu');
    expect((att['local_ai_model'] as Map)['external_calls'], 0);
    // Legacy deterministic-only bundles (pre local model) remain valid.
    final legacy = Map<String, dynamic>.from(att)..remove('local_ai_model');
    expect(validateAttestation(legacy).ok, isTrue);
    expect(att['hosting'], contains('serverpod-cloud'));
    expect(att['air_gapped_profile'], isFalse);
    expect(att['transport_tls'], 'platform-controlled');

    final lied = Map<String, dynamic>.from(att)..['air_gapped_profile'] = true;
    expect(validateAttestation(lied).ok, isFalse);
    final external = Map<String, dynamic>.from(att)..['external_ai_calls'] = 1;
    expect(validateAttestation(external).ok, isFalse);
  });

  test('evidence bundle verifies offline; 1-char tamper fails deterministically + CLI exit codes', () async {
    final signing = generateSigningKeyPair();
    final kem = generateKemKeyPair();
    final chain = buildChain(6);
    final att = buildAttestation(
      ledgerHeadSeq: 6,
      ledgerHeadHash: chain.last['entryHash'] as String,
      signingKeyFingerprint: signingKeyFingerprint(signing['public'] as Map<String, dynamic>),
      kemKeyFingerprint: kemKeyFingerprint(kem['public'] as Map<String, dynamic>),
    );
    final enc = encryptArtifact(
      plaintext: utf8.encode('original invoice fixture bytes'),
      kemPublicKey: kem['public'] as Map<String, dynamic>,
    );
    final artifacts = [
      {
        'kind': 'original',
        'fileName': 'invoice_420.json',
        'ciphertext': enc['ciphertext'],
        'wrappedDek': enc['wrappedDek'],
        'aeadAlg': 'AES-256-GCM',
      }
    ];
    final cp = signCheckpoint(
      headSeq: 6,
      headEntryHash: chain.last['entryHash'] as String,
      scope: 'invoice:1',
      signedAt: DateTime.utc(2026, 12, 19),
      signingPrivateKey: signing['private'] as Map<String, dynamic>,
      signingPublicKey: signing['public'] as Map<String, dynamic>,
    );
    final bundle = buildSignedEvidenceBundle(
      scope: 'invoice',
      invoice: {'id': 1, 'invoice_number': 'INV-4200', 'status': 'needs_review'},
      auditEntries: chain,
      attestation: att,
      signingPublicKey: signing['public'] as Map<String, dynamic>,
      signingPrivateKey: signing['private'] as Map<String, dynamic>,
      checkpoints: [cp],
      encryptedArtifacts: artifacts,
    );
    final bundleJson = jsonEncode(bundle);
    final trustedFp =
        signingKeyFingerprint(signing['public'] as Map<String, dynamic>);
    final report = verifyEvidenceBundle(
      bundleJson,
      expectedSigningKeyFingerprint: trustedFp,
    );
    expect(report.valid, isTrue, reason: report.errors.join('; '));
    expect(report.checks.values.every((v) => v), isTrue);

    // decrypt artifacts offline
    final decrypted = decryptBundleArtifacts(bundle, kem['private'] as Map<String, dynamic>);
    expect(decrypted.length, 1);
    expect(utf8.decode(base64.decode(decrypted.first['plaintext_base64'] as String)),
        'original invoice fixture bytes');

    // Tamper 1 character in an audit entry payload.
    final tampered = bundleJson.replaceFirst('Deterministic step 3 produced reasoning.', 'Deterministic step 3 produced reasoningX');
    expect(tampered, isNot(bundleJson));
    final bad = verifyEvidenceBundle(
      tampered,
      expectedSigningKeyFingerprint: trustedFp,
    );
    expect(bad.valid, isFalse);
    expect(bad.brokenEntryRef, 3);
    expect(bad.errors.any((e) => e.contains('entryHash mismatch')), isTrue);

    // Tamper a character in signature.
    final sig = Map<String, dynamic>.from(bundle['signature'] as Map);
    final ed = unb64(sig['ed25519'] as String)..[10] ^= 0x01;
    sig['ed25519'] = b64(ed);
    final tamperedBundle = {...bundle, 'signature': sig};
    final badSig = verifyEvidenceBundle(
      canonicalJson(tamperedBundle),
      expectedSigningKeyFingerprint: trustedFp,
    );
    expect(badSig.valid, isFalse);
    expect(badSig.checks['signature'], isFalse);

    // CLI offline verifier: valid exits 0, tampered exits 1.
    final dir = await Directory.systemTemp.createTemp('iflow_verify_');
    try {
      final goodFile = File('${dir.path}/good.json')..writeAsStringSync(bundleJson);
      final badFile = File('${dir.path}/bad.json')..writeAsStringSync(tampered);
      final good = await Process.run(Platform.resolvedExecutable, [
        'run',
        'tools/verify_bundle.dart',
        goodFile.path,
        '--expected-fp',
        trustedFp,
      ]);
      expect(good.exitCode, 0, reason: '${good.stdout}\n${good.stderr}');
      expect(good.stdout.toString(), contains('PASS'));
      final badRun = await Process.run(Platform.resolvedExecutable, [
        'run',
        'tools/verify_bundle.dart',
        badFile.path,
        '--expected-fp',
        trustedFp,
      ]);
      expect(badRun.exitCode, 1);
      expect(badRun.stdout.toString(), contains('FAIL'));
      expect(badRun.stdout.toString(), contains('seq=3'));
    } finally {
      await dir.delete(recursive: true);
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
