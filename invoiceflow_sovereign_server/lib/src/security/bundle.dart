import 'dart:convert';
import 'dart:typed_data';

import 'attestation.dart';
import 'canonical_json.dart';
import 'crypto_primitives.dart';
import 'ledger.dart';

const evidenceBundleFormat = 'invoiceflow-sovereign-evidence-v1';
const bundleSignatureDomain = 'evidence-bundle';

Map<String, dynamic> _bundleCore(Map<String, dynamic> bundle) => {
      'format': bundle['format'],
      'scope': bundle['scope'],
      'invoice': bundle['invoice'],
      'manifest': bundle['manifest'],
      'audit_entries': bundle['audit_entries'],
      'checkpoints': bundle['checkpoints'],
      'attestation': bundle['attestation'],
      'public_keys': bundle['public_keys'],
      'encrypted_artifacts': bundle['encrypted_artifacts'],
    };

/// Build and hybrid-sign a self-contained offline-verifiable evidence bundle.
Map<String, dynamic> buildSignedEvidenceBundle({
  required String scope,
  Map<String, dynamic>? invoice,
  required List<Map<String, dynamic>> auditEntries,
  required Map<String, dynamic> attestation,
  required Map<String, dynamic> signingPublicKey,
  required Map<String, dynamic> signingPrivateKey,
  List<Map<String, dynamic>> checkpoints = const [],
  List<Map<String, dynamic>> encryptedArtifacts = const [],
  DateTime? generatedAt,
}) {
  final headSeq = auditEntries.isEmpty ? 0 : auditEntries.last['seq'] as int;
  final headHash = auditEntries.isEmpty
      ? genesisPrevHash
      : auditEntries.last['entryHash'] as String;
  final invoiceJson = invoice == null ? null : canonicalJson(invoice);
  final artifactChecksums = encryptedArtifacts
      .map((a) => {
            'kind': a['kind'],
            'fileName': a['fileName'],
            'ciphertext_sha256':
                sha256HexOfString((a['ciphertext'] ?? '').toString()),
          })
      .toList();
  final manifest = {
    'format': evidenceBundleFormat,
    'scope': scope,
    'generated_at': (generatedAt ?? DateTime.now()).toUtc().toIso8601String(),
    'invoice_sha256':
        invoiceJson == null ? null : sha256HexOfString(invoiceJson),
    'entries_count': auditEntries.length,
    'head_seq': headSeq,
    'head_entry_hash': headHash,
    'artifact_checksums': artifactChecksums,
  };

  final bundle = <String, dynamic>{
    'format': evidenceBundleFormat,
    'scope': scope,
    'invoice': invoice,
    'manifest': manifest,
    'audit_entries': auditEntries,
    'checkpoints': checkpoints,
    'attestation': attestation,
    'public_keys': {
      'signing': signingPublicKey,
    },
    'encrypted_artifacts': encryptedArtifacts,
  };
  final coreBytes = Uint8List.fromList(utf8.encode(canonicalJson(_bundleCore(bundle))));
  bundle['signature'] = signHybrid(signingPrivateKey, coreBytes, bundleSignatureDomain);
  return bundle;
}

class BundleVerifyReport {
  final bool valid;
  final Map<String, bool> checks;
  final int? brokenEntryRef;
  final List<String> errors;

  const BundleVerifyReport({
    required this.valid,
    required this.checks,
    this.brokenEntryRef,
    required this.errors,
  });

  Map<String, dynamic> toJson() => {
        'valid': valid,
        'checks': checks,
        'broken_entry_ref': brokenEntryRef,
        'errors': errors,
      };
}

BundleVerifyReport verifyEvidenceBundle(String bundleJson) {
  final checks = <String, bool>{
    'parse': false,
    'format': false,
    'chain': false,
    'manifest': false,
    'signature': false,
    'attestation': false,
  };
  final errors = <String>[];
  int? brokenSeq;
  Map<String, dynamic> bundle;
  try {
    final decoded = jsonDecode(bundleJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Bundle root is not a JSON object');
    }
    bundle = decoded;
    checks['parse'] = true;
  } catch (e) {
    return BundleVerifyReport(
      valid: false,
      checks: checks,
      errors: ['JSON parse failed: $e'],
    );
  }

  try {
    if (bundle['format'] != evidenceBundleFormat) {
      errors.add('Unsupported bundle format: ${bundle['format']}');
    } else {
      checks['format'] = true;
    }

    final entriesRaw = bundle['audit_entries'];
    final entries = <Map<String, dynamic>>[];
    if (entriesRaw is List) {
      for (final e in entriesRaw) {
        if (e is Map<String, dynamic>) {
          entries.add(e);
        } else if (e is Map) {
          entries.add(Map<String, dynamic>.from(e));
        }
      }
    }
    final manifest = bundle['manifest'] is Map
        ? Map<String, dynamic>.from(bundle['manifest'] as Map)
        : <String, dynamic>{};
    final chain = verifyChain(
      entries,
      expectedHeadSeq: manifest['head_seq'] as int?,
      expectedHeadEntryHash: manifest['head_entry_hash'] as String?,
    );
    checks['chain'] = chain.ok;
    brokenSeq = chain.brokenSeq;
    if (!chain.ok) {
      errors.add(chain.reason ?? 'Hash-chain verification failed');
    }

    // Invoice checksum.
    final invoiceJson =
        bundle['invoice'] == null ? null : canonicalJson(bundle['invoice']);
    final expectedInvoiceHash = manifest['invoice_sha256'];
    final actualInvoiceHash =
        invoiceJson == null ? null : sha256HexOfString(invoiceJson);
    if (expectedInvoiceHash != actualInvoiceHash) {
      errors.add('invoice_sha256 mismatch (invoice payload mutated)');
    }
    if (manifest['entries_count'] != entries.length) {
      errors.add('entries_count mismatch (entries added/removed)');
    }
    if (manifest['format'] != evidenceBundleFormat) {
      errors.add('manifest format mismatch');
    }
    checks['manifest'] = expectedInvoiceHash == actualInvoiceHash &&
        manifest['entries_count'] == entries.length &&
        manifest['format'] == evidenceBundleFormat;

    // Hybrid signature over canonical bundle core.
    try {
      final publicKeys = bundle['public_keys'];
      final signingPub = Map<String, dynamic>.from(publicKeys['signing'] as Map);
      final signature = Map<String, dynamic>.from(bundle['signature'] as Map);
      final coreBytes = Uint8List.fromList(
          utf8.encode(canonicalJson(_bundleCore(bundle))));
      final sigOk = verifyHybrid(
          signingPub, coreBytes, bundleSignatureDomain, signature);
      checks['signature'] = sigOk;
      if (!sigOk) {
        errors.add('Hybrid Ed25519+ML-DSA-65 signature verification failed');
      }
    } catch (e) {
      checks['signature'] = false;
      errors.add('Signature verification error: $e');
    }

    // Attestation truthfulness + ledger head binding.
    final att = validateAttestation(bundle['attestation']);
    final attMap = bundle['attestation'] is Map
        ? Map<String, dynamic>.from(bundle['attestation'] as Map)
        : <String, dynamic>{};
    final ledger = attMap['ledger'];
    final headMatches = ledger is Map &&
        ledger['head_seq'] == manifest['head_seq'] &&
        ledger['head_entry_hash'] == manifest['head_entry_hash'];
    checks['attestation'] = att.ok && headMatches;
    if (!att.ok) errors.addAll(att.errors.map((e) => 'attestation: $e'));
    if (!headMatches) errors.add('attestation ledger head does not match manifest');

    // Checkpoints verify (if present).
    final cps = bundle['checkpoints'];
    if (cps is List && cps.isNotEmpty) {
      for (var i = 0; i < cps.length; i++) {
        if (cps[i] is! Map || !verifyCheckpoint(Map<String, dynamic>.from(cps[i] as Map))) {
          errors.add('checkpoint[$i] hybrid signature invalid');
          checks['signature'] = false;
        }
      }
    }
  } catch (e) {
    errors.add('Verification error: $e');
  }

  final valid = checks.values.every((v) => v) && errors.isEmpty;
  return BundleVerifyReport(
    valid: valid,
    checks: checks,
    brokenEntryRef: brokenSeq,
    errors: errors,
  );
}

/// Decrypt artifacts in a verified bundle using the archive/recipient KEM private key.
List<Map<String, dynamic>> decryptBundleArtifacts(
  Map<String, dynamic> bundle,
  Map<String, dynamic> kemPrivateKey,
) {
  final out = <Map<String, dynamic>>[];
  final artifacts = bundle['encrypted_artifacts'];
  if (artifacts is! List) return out;
  for (final a in artifacts) {
    final m = Map<String, dynamic>.from(a as Map);
    final bytes = decryptArtifact(
      artifact: {
        'wrappedDek': m['wrappedDek'],
        'ciphertext': m['ciphertext'],
      },
      kemPrivateKey: kemPrivateKey,
    );
    out.add({
      'kind': m['kind'],
      'fileName': m['fileName'],
      'plaintext_base64': b64(bytes),
    });
  }
  return out;
}
