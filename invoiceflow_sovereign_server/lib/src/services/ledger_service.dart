import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:hashlib/hashlib.dart' show hkdf;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/attestation.dart';
import '../security/crypto_primitives.dart';
import '../security/ledger.dart';

const liveAuditChannel = 'live_audit_feed';

class LedgerKeys {
  final Map<String, dynamic> signingPublic;
  final Map<String, dynamic> signingPrivate;
  final Map<String, dynamic> kemPublic;
  final Map<String, dynamic> kemPrivate;
  final String signingFingerprint;
  final String kemFingerprint;

  const LedgerKeys({
    required this.signingPublic,
    required this.signingPrivate,
    required this.kemPublic,
    required this.kemPrivate,
    required this.signingFingerprint,
    required this.kemFingerprint,
  });
}

class LedgerService {
  static Future<void> _lock = Future.value();

  static Future<T> _synchronized<T>(Future<T> Function() fn) async {
    final completer = Completer<void>();
    final previous = _lock;
    _lock = completer.future;
    await previous;
    try {
      return await fn();
    } finally {
      completer.complete();
    }
  }

  // -------------------------------------------------------------------------
  // Key registry (hybrid signing + hybrid KEM)
  // -------------------------------------------------------------------------
  static const _encPrefix = 'enc:v1:';

  /// Key-encryption key derived from a server-only secret (never stored in DB).
  static Uint8List _kek(Session session) {
    final secret = session.passwords['serviceSecret'] ??
        session.passwords['jwtHmacSha512PrivateKey'];
    if (secret == null || secret.isEmpty) {
      throw StateError('KEY_WRAP_SECRET_MISSING');
    }
    return Uint8List.fromList(hkdf(
      utf8.encode(secret),
      info: 'invoiceflow-sovereign/key-registry-kek/v1'.codeUnits,
      keyLength: 32,
    ).bytes);
  }

  static String _aadFor(String purpose) =>
      'invoiceflow-key-registry/v1/$purpose';

  static String _sealPrivate(
      Session session, String purpose, Map<String, dynamic> priv) {
    final sealed = sealAesGcm(
      utf8.encode(jsonEncode(priv)),
      _kek(session),
      aad: _aadFor(purpose),
    );
    return '$_encPrefix$sealed';
  }

  static Map<String, dynamic> _openPrivate(
      Session session, String purpose, String stored) {
    if (!stored.startsWith(_encPrefix)) {
      throw StateError('LEGACY_PLAINTEXT_KEY_NOT_MIGRATED');
    }
    final raw = openAesGcm(
      stored.substring(_encPrefix.length),
      _kek(session),
      aad: _aadFor(purpose),
    );
    return Map<String, dynamic>.from(jsonDecode(utf8.decode(raw)) as Map);
  }

  static Future<KeyRegistry> _migrateIfPlaintext(
      Session session, KeyRegistry row) async {
    final stored = row.privateKeyBase64;
    if (stored == null || stored.startsWith(_encPrefix)) return row;
    // One-time transparent migration for legacy demo rows.
    final priv = Map<String, dynamic>.from(jsonDecode(stored) as Map);
    final enc = _sealPrivate(session, row.purpose, priv);
    final updated = row.copyWith(privateKeyBase64: enc);
    return KeyRegistry.db.updateRow(session, updated);
  }

  static Future<void> ensureKeys(Session session, int workspaceId) async {
    final signing = await KeyRegistry.db.findFirstRow(
      session,
      where: (t) =>
          t.workspaceId.equals(workspaceId) & t.purpose.equals('signing'),
    );
    if (signing == null) {
      final kp = generateSigningKeyPair();
      final pub = Map<String, dynamic>.from(kp['public'] as Map);
      final priv = Map<String, dynamic>.from(kp['private'] as Map);
      await KeyRegistry.db.insertRow(
        session,
        KeyRegistry(
          workspaceId: workspaceId,
          purpose: 'signing',
          algIds: 'Ed25519+ML-DSA-65',
          publicKeyBase64: jsonEncode(pub),
          keyFingerprint: signingKeyFingerprint(pub),
          privateKeyBase64: _sealPrivate(session, 'signing', priv),
        ),
      );
    }
    final kem = await KeyRegistry.db.findFirstRow(
      session,
      where: (t) => t.workspaceId.equals(workspaceId) & t.purpose.equals('kem'),
    );
    if (kem == null) {
      final kp = generateKemKeyPair();
      final pub = Map<String, dynamic>.from(kp['public'] as Map);
      final priv = Map<String, dynamic>.from(kp['private'] as Map);
      await KeyRegistry.db.insertRow(
        session,
        KeyRegistry(
          workspaceId: workspaceId,
          purpose: 'kem',
          algIds: 'X25519+ML-KEM-768',
          publicKeyBase64: jsonEncode(pub),
          keyFingerprint: kemKeyFingerprint(pub),
          privateKeyBase64: _sealPrivate(session, 'kem', priv),
        ),
      );
    }
  }

  static Future<LedgerKeys> getKeys(Session session, int workspaceId) async {
    await ensureKeys(session, workspaceId);
    var signing = (await KeyRegistry.db.findFirstRow(
      session,
      where: (t) =>
          t.workspaceId.equals(workspaceId) & t.purpose.equals('signing'),
    ))!;
    var kem = (await KeyRegistry.db.findFirstRow(
      session,
      where: (t) => t.workspaceId.equals(workspaceId) & t.purpose.equals('kem'),
    ))!;
    signing = await _migrateIfPlaintext(session, signing);
    kem = await _migrateIfPlaintext(session, kem);
    final signingPub =
        Map<String, dynamic>.from(jsonDecode(signing.publicKeyBase64) as Map);
    final signingPriv = _openPrivate(
        session, 'signing', signing.privateKeyBase64!);
    final kemPub =
        Map<String, dynamic>.from(jsonDecode(kem.publicKeyBase64) as Map);
    final kemPriv = _openPrivate(session, 'kem', kem.privateKeyBase64!);
    return LedgerKeys(
      signingPublic: signingPub,
      signingPrivate: signingPriv,
      kemPublic: kemPub,
      kemPrivate: kemPriv,
      signingFingerprint: signing.keyFingerprint,
      kemFingerprint: kem.keyFingerprint,
    );
  }

  // -------------------------------------------------------------------------
  // Audit ledger (global SHA-256 hash chain)
  // -------------------------------------------------------------------------
  static Future<AuditEntry> appendAudit(
    Session session, {
    required int workspaceId,
    required int? invoiceId,
    required String actor,
    required String actorRole,
    required String action,
    required String reasoning,
    required double confidence,
    String? ruleFired,
    String? inputSnapshot,
    String? outputSnapshot,
    int durationMs = 0,
    bool broadcast = true,
  }) {
    return _synchronized(() async {
      final last = await AuditEntry.db.findFirstRow(
        session,
        where: (t) => t.workspaceId.equals(workspaceId),
        orderBy: (t) => t.seq.desc(),
      );
      final prev = last?.entryHash ?? genesisPrevHash;
      final seq = (last?.seq ?? 0) + 1;
      final now = DateTime.now().toUtc();
      final created = DateTime.utc(
        now.year,
        now.month,
        now.day,
        now.hour,
        now.minute,
        now.second,
        now.millisecond,
      );
      final entryMap = <String, dynamic>{
        'seq': seq,
        'invoiceId': invoiceId,
        'actor': actor,
        'actorRole': actorRole,
        'action': action,
        'reasoning': reasoning,
        'confidence': confidence,
        'ruleFired': ruleFired,
        'inputSnapshot': inputSnapshot,
        'outputSnapshot': outputSnapshot,
        'durationMs': durationMs,
        'createdAt': created.toIso8601String(),
      };
      final materialized = materializeEntry(entryMap, prevHash: prev);
      final row = await AuditEntry.db.insertRow(
        session,
        AuditEntry(
          workspaceId: workspaceId,
          seq: seq,
          invoiceId: invoiceId,
          actor: actor,
          actorRole: actorRole,
          action: action,
          reasoning: reasoning,
          confidence: confidence,
          ruleFired: ruleFired,
          inputSnapshot: inputSnapshot,
          outputSnapshot: outputSnapshot,
          durationMs: durationMs,
          prevHash: prev,
          entryHash: materialized['entryHash'] as String,
          createdAt: created,
        ),
      );
      if (broadcast) {
        try {
          await session.messages.postMessage(
            liveAuditChannel,
            row,
            scope: MessageScope.local,
          );
        } catch (_) {
          // Live feed delivery must never break audit persistence.
        }
      }
      return row;
    });
  }

  static Map<String, dynamic> auditEntryToChainMap(AuditEntry e) => {
        'seq': e.seq,
        'invoiceId': e.invoiceId,
        'actor': e.actor,
        'actorRole': e.actorRole,
        'action': e.action,
        'reasoning': e.reasoning,
        'confidence': e.confidence,
        'ruleFired': e.ruleFired,
        'inputSnapshot': e.inputSnapshot,
        'outputSnapshot': e.outputSnapshot,
        'durationMs': e.durationMs,
        'createdAt': e.createdAt.toUtc().toIso8601String(),
        'prevHash': e.prevHash,
        'entryHash': e.entryHash,
      };

  static Future<List<AuditEntry>> allEntries(Session session, int workspaceId) =>
      AuditEntry.db.find(
        session,
        where: (t) => t.workspaceId.equals(workspaceId),
        orderBy: (t) => t.seq.asc(),
      );

  static Future<ChainVerifyResult> verifyLedger(Session session, int workspaceId) async {
    final entries = await allEntries(session, workspaceId);
    return verifyChain(entries.map(auditEntryToChainMap).toList());
  }

  static Future<Map<String, dynamic>> ledgerHead(Session session, int workspaceId) async {
    final last = await AuditEntry.db.findFirstRow(
      session,
      where: (t) => t.workspaceId.equals(workspaceId),
      orderBy: (t) => t.seq.desc(),
    );
    return {
      'seq': last?.seq ?? 0,
      'entry_hash': last?.entryHash ?? genesisPrevHash,
    };
  }

  // -------------------------------------------------------------------------
  // Signed checkpoints
  // -------------------------------------------------------------------------
  static Future<Map<String, dynamic>> signCheckpoint(
    Session session,
    int workspaceId,
    String scope,
  ) async {
    final keys = await getKeys(session, workspaceId);
    final head = await ledgerHead(session, workspaceId);
    final signedAt = DateTime.now().toUtc();
    final cp = signCheckpointHybrid(
      headSeq: head['seq'] as int,
      headEntryHash: head['entry_hash'] as String,
      scope: scope,
      signedAt: signedAt,
      signingPrivateKey: keys.signingPrivate,
      signingPublicKey: keys.signingPublic,
    );
    await LedgerCheckpoint.db.insertRow(
      session,
      LedgerCheckpoint(
        workspaceId: workspaceId,
        headSeq: head['seq'] as int,
        headEntryHash: head['entry_hash'] as String,
        scope: scope,
        signatureJson: jsonEncode(cp),
        publicKeyIdsJson: jsonEncode({
          'signing': keys.signingFingerprint,
        }),
        signedAt: signedAt,
      ),
    );
    return cp;
  }

  static Future<List<Map<String, dynamic>>> checkpoints(
    Session session,
    int workspaceId, {
    String? scope,
  }) async {
    final rows = await LedgerCheckpoint.db.find(
      session,
      where: scope == null
          ? (t) => t.workspaceId.equals(workspaceId)
          : (t) => t.workspaceId.equals(workspaceId) & t.scope.equals(scope),
      orderBy: (t) => t.id.asc(),
    );
    return rows
        .map((c) => jsonDecode(c.signatureJson) as Map<String, dynamic>)
        .toList();
  }

  // -------------------------------------------------------------------------
  // Attestation + evidence bundle
  // -------------------------------------------------------------------------
  static Future<Map<String, dynamic>> buildCurrentAttestation(
    Session session,
    int workspaceId,
  ) async {
    final keys = await getKeys(session, workspaceId);
    final head = await ledgerHead(session, workspaceId);
    return buildAttestation(
      ledgerHeadSeq: head['seq'] as int,
      ledgerHeadHash: head['entry_hash'] as String,
      signingKeyFingerprint: keys.signingFingerprint,
      kemKeyFingerprint: keys.kemFingerprint,
    );
  }
}

/// Alias mapping to the security layer function name (avoids name clash with
/// this service's [LedgerService.signCheckpoint]).
Map<String, dynamic> signCheckpointHybrid({
  required int headSeq,
  required String headEntryHash,
  required String scope,
  required DateTime signedAt,
  required Map<String, dynamic> signingPrivateKey,
  required Map<String, dynamic> signingPublicKey,
}) =>
    signCheckpoint(
      headSeq: headSeq,
      headEntryHash: headEntryHash,
      scope: scope,
      signedAt: signedAt,
      signingPrivateKey: signingPrivateKey,
      signingPublicKey: signingPublicKey,
    );
