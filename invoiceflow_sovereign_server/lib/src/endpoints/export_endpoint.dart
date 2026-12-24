import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/bundle.dart';
import '../security/canonical_json.dart';
import '../security/crypto_primitives.dart';
import '../services/auth_service.dart';
import '../services/ledger_service.dart';
import '../services/serialization.dart';

class ExportEndpoint extends Endpoint {
  Future<String> exportInvoiceBundle(
    Session session,
    String token,
    int invoiceId,
  ) async {
    final ctx = await AuthService.require(session, token);
    final inv = await Invoice.db.findFirstRow(
      session,
      where: (t) =>
          t.id.equals(invoiceId) & t.workspaceId.equals(ctx.workspaceId),
    );
    if (inv == null) throw ApiException(code: 'NOT_FOUND', message: 'Invoice $invoiceId not found.');
    return _export(session, ctx, scope: 'invoice', invoice: inv);
  }

  Future<String> exportRegisterBundle(Session session, String token) async {
    final ctx = await AuthService.require(session, token);
    return _export(session, ctx, scope: 'register', invoice: null);
  }

  Future<String> verifyBundle(
    Session session,
    String token,
    String bundleJson,
  ) async {
    final ctx = await AuthService.require(session, token);
    final keys = await LedgerService.getKeys(session, ctx.workspaceId);
    final report = verifyEvidenceBundle(
      bundleJson,
      expectedSigningKeyFingerprint: keys.signingFingerprint,
    );
    return jsonEncode(report.toJson());
  }

  Future<String> getPublicKeys(Session session, String token) async {
    final ctx = await AuthService.require(session, token);
    final keys = await LedgerService.getKeys(session, ctx.workspaceId);
    return jsonEncode({
      'signing': {
        'alg': 'Ed25519+ML-DSA-65',
        'public_key': keys.signingPublic,
        'fingerprint': keys.signingFingerprint,
      },
      'kem': {
        'alg': 'X25519+ML-KEM-768',
        'public_key': keys.kemPublic,
        'fingerprint': keys.kemFingerprint,
      },
    });
  }

  Future<String> _export(
    Session session,
    AuthContext ctx, {
    required String scope,
    Invoice? invoice,
  }) async {
    final keys = await LedgerService.getKeys(session, ctx.workspaceId);
    // Audit the export itself before snapshotting the ledger so the evidence
    // bundle includes its own export event (FR-08).
    await LedgerService.appendAudit(
      session,
      workspaceId: ctx.workspaceId,
      invoiceId: invoice?.id,
      actor: ctx.user.email,
      actorRole: ctx.role,
      action: 'export_bundle',
      reasoning:
          'Exported signed evidence bundle (scope=$scope${invoice == null ? '' : ', invoice=${invoice.invoiceNumber}'}) by ${ctx.user.email}.',
      confidence: 1.0,
      ruleFired: 'evidence_exported',
      inputSnapshot: jsonEncode({
        'scope': scope,
        'invoice_id': invoice?.id,
      }),
      outputSnapshot: jsonEncode({'format': evidenceBundleFormat}),
    );
    final entries = await LedgerService.allEntries(session, ctx.workspaceId);
    final chain = entries.map(LedgerService.auditEntryToChainMap).toList();
    final headSeq = entries.isEmpty ? 0 : entries.last.seq;
    final headHash =
        entries.isEmpty ? '0' * 64 : entries.last.entryHash;

    final invoicePayload = invoice == null ? null : invoiceMap(invoice);
    final encryptedArtifacts = <Map<String, dynamic>>[];
    if (invoicePayload != null) {
      final plaintext = utf8.encode(canonicalJson(invoicePayload));
      final enc = encryptArtifact(
        plaintext: plaintext,
        kemPublicKey: keys.kemPublic,
      );
      encryptedArtifacts.add({
        'kind': 'invoice_record',
        'fileName': 'invoice_${invoice!.id}.json',
        'alg': 'AES-256-GCM',
        'ciphertext': enc['ciphertext'],
        'wrappedDek': enc['wrappedDek'],
      });
      await Artifact.db.insertRow(
        session,
        Artifact(
          workspaceId: ctx.workspaceId,
          invoiceId: invoice.id,
          kind: 'export_invoice_record',
          fileName: 'invoice_${invoice.id}.json',
          aeadAlg: 'AES-256-GCM',
          nonceBase64: enc['nonce'] as String,
          ciphertextBase64: enc['ciphertext'] as String,
          wrappedDekJson: jsonEncode(enc['wrappedDek']),
        ),
      );
    }

    final attestation = await LedgerService.buildCurrentAttestation(session, ctx.workspaceId);
    // Defensive: attestation ledger head must equal chain head.
    final attMap = Map<String, dynamic>.from(attestation);
    attMap['ledger'] = {
      'head_seq': headSeq,
      'head_entry_hash': headHash,
    };

    final exportScope =
        scope == 'invoice' ? 'export:invoice:${invoice!.id}' : 'export:register';
    final cp = await LedgerService.signCheckpoint(session, ctx.workspaceId, exportScope);

    final bundle = buildSignedEvidenceBundle(
      scope: scope,
      invoice: invoicePayload,
      auditEntries: chain,
      attestation: attMap,
      signingPublicKey: keys.signingPublic,
      signingPrivateKey: keys.signingPrivate,
      checkpoints: [cp],
      encryptedArtifacts: encryptedArtifacts,
    );

    final bundleJson = canonicalJson(bundle);
    final checksum = sha256HexOfString(bundleJson);
    final row = await ExportBundle.db.insertRow(
      session,
      ExportBundle(
        workspaceId: ctx.workspaceId,
        scope: scope,
        invoiceId: invoice?.id,
        manifestJson: canonicalJson(bundle['manifest']),
        wrappedKeysJson: jsonEncode({
          'kem_alg': 'X25519+ML-KEM-768',
          'kem_key_fingerprint': keys.kemFingerprint,
          'recipient': 'archive',
        }),
        signatureJson: jsonEncode(bundle['signature']),
        checksum: checksum,
        createdBy: ctx.user.email,
      ),
    );

    return jsonEncode({
      'export_id': row.id,
      'scope': scope,
      'invoice_id': invoice?.id,
      'file_name': scope == 'invoice'
          ? 'invoice_${invoice!.id}_evidence.json'
          : 'register_evidence.json',
      'checksum_sha256': checksum,
      'attestation': attMap,
      'bundle': bundle,
    });
  }
}
