import 'dart:convert';
import 'dart:typed_data';

import 'canonical_json.dart';
import 'crypto_primitives.dart';

const genesisPrevHash =
    '0000000000000000000000000000000000000000000000000000000000000000';

/// Canonical payload used in entry hashing (excludes prevHash/entryHash/signatures).
Map<String, dynamic> entryPayload(Map<String, dynamic> entry) {
  return {
    'seq': entry['seq'],
    'invoiceId': entry['invoiceId'],
    'actor': entry['actor'],
    'actorRole': entry['actorRole'],
    'action': entry['action'],
    'reasoning': entry['reasoning'],
    'confidence': entry['confidence'],
    'ruleFired': entry['ruleFired'],
    'inputSnapshot': entry['inputSnapshot'],
    'outputSnapshot': entry['outputSnapshot'],
    'durationMs': entry['durationMs'],
    'createdAt': entry['createdAt'],
  };
}

String computeEntryHash(String prevHash, Map<String, dynamic> entry) {
  final payload = canonicalJson(entryPayload(entry));
  return sha256Hex(utf8.encode('$prevHash$payload'));
}

Map<String, dynamic> materializeEntry(
  Map<String, dynamic> entry, {
  required String prevHash,
}) {
  final copy = Map<String, dynamic>.from(entry);
  copy['prevHash'] = prevHash;
  copy['entryHash'] = computeEntryHash(prevHash, copy);
  return copy;
}

class ChainVerifyResult {
  final bool ok;
  final int? headSeq;
  final String? headEntryHash;
  final int? brokenSeq;
  final String? brokenEntryRef;
  final String? reason;

  const ChainVerifyResult({
    required this.ok,
    this.headSeq,
    this.headEntryHash,
    this.brokenSeq,
    this.brokenEntryRef,
    this.reason,
  });

  Map<String, dynamic> toJson() => {
        'ok': ok,
        'head_seq': headSeq,
        'head_entry_hash': headEntryHash,
        'broken_seq': brokenSeq,
        'broken_entry_ref': brokenEntryRef,
        'reason': reason,
      };
}

/// Verify an ordered full hash chain. Expects entries starting at seq 1 with
/// prevHash = 64 zeros. Any mutation of payload/prevHash/hash fails with the
/// exact broken entry reference.
ChainVerifyResult verifyChain(
  List<Map<String, dynamic>> entries, {
  String expectedGenesisPrev = genesisPrevHash,
  int? expectedHeadSeq,
  String? expectedHeadEntryHash,
}) {
  var prev = expectedGenesisPrev;
  var expectedSeq = 1;
  for (final e in entries) {
    final seq = e['seq'];
    final ref = 'seq=$seq';
    if (seq is! int || seq != expectedSeq) {
      return ChainVerifyResult(
        ok: false,
        brokenSeq: seq is int ? seq : null,
        brokenEntryRef: ref,
        reason: 'Expected seq $expectedSeq but found $seq ($ref)',
      );
    }
    if (e['prevHash'] != prev) {
      return ChainVerifyResult(
        ok: false,
        brokenSeq: seq,
        brokenEntryRef: ref,
        reason: 'prevHash mismatch at $ref (chain link broken)',
      );
    }
    final computed = computeEntryHash(prev, e);
    if (e['entryHash'] != computed) {
      return ChainVerifyResult(
        ok: false,
        brokenSeq: seq,
        brokenEntryRef: ref,
        reason: 'entryHash mismatch at $ref (payload mutated or hash invalid)',
      );
    }
    prev = computed;
    expectedSeq++;
  }
  final headSeq = entries.isEmpty ? 0 : entries.last['seq'] as int;
  final headHash = entries.isEmpty ? expectedGenesisPrev : entries.last['entryHash'] as String;
  if (expectedHeadSeq != null && expectedHeadSeq != headSeq) {
    return ChainVerifyResult(
      ok: false,
      headSeq: headSeq,
      headEntryHash: headHash,
      brokenSeq: headSeq,
      brokenEntryRef: 'head(seq=$headSeq)',
      reason: 'Head seq mismatch: expected $expectedHeadSeq, found $headSeq',
    );
  }
  if (expectedHeadEntryHash != null && expectedHeadEntryHash != headHash) {
    return ChainVerifyResult(
      ok: false,
      headSeq: headSeq,
      headEntryHash: headHash,
      brokenSeq: headSeq,
      brokenEntryRef: 'head(seq=$headSeq)',
      reason: 'Head entryHash mismatch',
    );
  }
  return ChainVerifyResult(
    ok: true,
    headSeq: headSeq,
    headEntryHash: headHash,
  );
}

// ---------------------------------------------------------------------------
// Signed checkpoints
// ---------------------------------------------------------------------------
const checkpointDomain = 'ledger-checkpoint';

Map<String, dynamic> checkpointBody({
  required int headSeq,
  required String headEntryHash,
  required String scope,
  required String signedAt,
}) =>
    {
      'headSeq': headSeq,
      'headEntryHash': headEntryHash,
      'scope': scope,
      'signedAt': signedAt,
    };

Map<String, dynamic> signCheckpoint({
  required int headSeq,
  required String headEntryHash,
  required String scope,
  required DateTime signedAt,
  required Map<String, dynamic> signingPrivateKey,
  required Map<String, dynamic> signingPublicKey,
}) {
  final body = checkpointBody(
    headSeq: headSeq,
    headEntryHash: headEntryHash,
    scope: scope,
    signedAt: signedAt.toUtc().toIso8601String(),
  );
  final sig = signHybrid(
    signingPrivateKey,
    Uint8List.fromList(utf8.encode(canonicalJson(body))),
    checkpointDomain,
  );
  return {
    'body': body,
    'signature': sig,
    'publicKey': signingPublicKey,
  };
}

bool verifyCheckpoint(Map<String, dynamic> checkpoint) {
  try {
    final body = checkpoint['body'] as Map<String, dynamic>;
    final sig = checkpoint['signature'] as Map<String, dynamic>;
    final pub = checkpoint['publicKey'] as Map<String, dynamic>;
    return verifyHybrid(
      pub,
      Uint8List.fromList(utf8.encode(canonicalJson(body))),
      checkpointDomain,
      sig,
    );
  } catch (_) {
    return false;
  }
}
