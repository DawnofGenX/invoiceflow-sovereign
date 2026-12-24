import '../ai/semantic_guard.dart';

/// Truthful sovereignty attestation builder/validator.
/// Hosted demo runs on Serverpod Cloud (Frankfurt, EU) — it is NEVER described
/// as air-gapped. It is zero-external-AI-egress / sovereign-by-design.
Map<String, dynamic> buildAttestation({
  required int ledgerHeadSeq,
  required String ledgerHeadHash,
  required String signingKeyFingerprint,
  required String kemKeyFingerprint,
  String engineId = 'deterministic-rules-v1',
  DateTime? generatedAt,
}) {
  return {
    'engine_id': engineId,
    'local_ai_model': SemanticGuardEngine.metadata(),
    'external_ai_calls': 0,
    'egress_policy': 'deny-external-ai',
    'hosting': 'serverpod-cloud (eu-frankfurt)',
    'air_gapped_profile': false,
    'on_prem_profile_supported': true,
    'transport_tls': 'platform-controlled',
    'private_key_storage':
        'encrypted-at-rest (AES-256-GCM; KEK derived from server-only secret)',
    'pqc_signature': 'Ed25519+ML-DSA-65',
    'pqc_kem': 'X25519+ML-KEM-768',
    'aead': 'AES-256-GCM',
    'hash_chain': 'SHA-256',
    'public_keys': {
      'signing': {
        'alg': 'Ed25519+ML-DSA-65',
        'fingerprint': signingKeyFingerprint,
      },
      'kem': {
        'alg': 'X25519+ML-KEM-768',
        'fingerprint': kemKeyFingerprint,
      },
    },
    'ledger': {
      'head_seq': ledgerHeadSeq,
      'head_entry_hash': ledgerHeadHash,
    },
    'honesty_note':
        'Hosted service is zero-external-AI-egress and isolates each workspace on Serverpod Cloud (Frankfurt EU); it is not air-gapped. True air-gap requires the self-hosted on-prem profile. Transport TLS is platform-controlled. Each workspace has its own invoices, ledger, PQC keys, and memberships.',
    'generated_at': (generatedAt ?? DateTime.now()).toUtc().toIso8601String(),
  };
}

class AttestationValidation {
  final bool ok;
  final List<String> errors;

  const AttestationValidation({required this.ok, required this.errors});
}

AttestationValidation validateAttestation(dynamic attestation) {
  final errors = <String>[];
  if (attestation is! Map<String, dynamic>) {
    return const AttestationValidation(
      ok: false,
      errors: ['attestation is missing or not an object'],
    );
  }
  final a = attestation;
  if (a['engine_id'] != 'deterministic-rules-v1') {
    errors.add('engine_id must be deterministic-rules-v1');
  }
  if (a['external_ai_calls'] != 0) {
    errors.add('external_ai_calls must be 0 (zero external AI egress)');
  }
  final localAi = a['local_ai_model'];
  if (localAi != null) {
    if (localAi is! Map ||
        localAi['model_id'] != SemanticGuardEngine.modelId ||
        localAi['runtime'] != 'pure-dart-cpu' ||
        localAi['external_calls'] != 0) {
      errors.add(
          'local_ai_model must disclose the pure-Dart distilled model with zero external calls');
    }
  }
  if (a['egress_policy'] != 'deny-external-ai') {
    errors.add('egress_policy must be deny-external-ai');
  }
  final hosting = (a['hosting'] ?? '').toString();
  if (hosting.contains('serverpod-cloud') && a['air_gapped_profile'] == true) {
    errors.add(
        'air_gapped_profile cannot be true on hosted serverpod-cloud demo (truthfulness violation)');
  }
  if (a['air_gapped_profile'] is! bool) {
    errors.add('air_gapped_profile must be a boolean');
  }
  if (a['transport_tls'] != 'platform-controlled' &&
      hosting.contains('serverpod-cloud')) {
    errors.add('transport_tls must honestly be platform-controlled on Serverpod Cloud');
  }
  if (a['pqc_signature'] != 'Ed25519+ML-DSA-65') {
    errors.add('pqc_signature must be Ed25519+ML-DSA-65');
  }
  if (a['pqc_kem'] != 'X25519+ML-KEM-768') {
    errors.add('pqc_kem must be X25519+ML-KEM-768');
  }
  if (a['aead'] != 'AES-256-GCM') {
    errors.add('aead must be AES-256-GCM');
  }
  final keys = a['public_keys'];
  if (keys is! Map ||
      keys['signing'] is! Map ||
      (keys['signing']['fingerprint'] ?? '').toString().isEmpty ||
      keys['kem'] is! Map ||
      (keys['kem']['fingerprint'] ?? '').toString().isEmpty) {
    errors.add('public key fingerprints missing');
  }
  final ledger = a['ledger'];
  if (ledger is! Map ||
      ledger['head_seq'] is! int ||
      (ledger['head_entry_hash'] ?? '').toString().length != 64) {
    errors.add('ledger head (seq + 64-char hash) missing');
  }
  return AttestationValidation(ok: errors.isEmpty, errors: errors);
}
