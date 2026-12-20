import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cipherlib/cipherlib.dart'
    show AES, Ed25519, X25519;
import 'package:crypto/crypto.dart' as crypto;
import 'package:hashlib/hashlib.dart' show hkdf;
import 'package:pqcrypto/pqcrypto.dart'
    show DilithiumParams, MlDsa, PqcKem;

final _rng = Random.secure();

Uint8List randomBytes(int n) {
  final b = Uint8List(n);
  for (var i = 0; i < n; i++) {
    b[i] = _rng.nextInt(256);
  }
  return b;
}

String b64(List<int> bytes) => base64.encode(bytes);
Uint8List unb64(String s) => base64.decode(s);

String hexOf(List<int> bytes) {
  final sb = StringBuffer();
  for (final b in bytes) {
    sb.write(b.toRadixString(16).padLeft(2, '0'));
  }
  return sb.toString();
}

String sha256Hex(List<int> bytes) =>
    crypto.sha256.convert(bytes).toString();

String sha256HexOfString(String s) => sha256Hex(utf8.encode(s));

Map<String, dynamic> decodeJsonMap(String s) =>
    jsonDecode(s) as Map<String, dynamic>;

Uint8List domainMessage(String domain, List<int> payload) {
  final prefix = utf8.encode('invoiceflow-sovereign/$domain/v1\n');
  return Uint8List.fromList([...prefix, ...payload]);
}

// ---------------------------------------------------------------------------
// Hybrid signatures: Ed25519 + ML-DSA-65 (both must verify)
// ---------------------------------------------------------------------------
const _ed = Ed25519();
const _dsaParams = DilithiumParams.mlDsa65;

Map<String, dynamic> generateSigningKeyPair() {
  final edKp = _ed.keygen();
  final (mlPk, mlSk) = MlDsa.generateKeyPair(_dsaParams);
  return {
    'alg': 'Ed25519+ML-DSA-65',
    'public': {
      'alg': 'Ed25519+ML-DSA-65',
      'ed25519': b64(edKp.publicKey),
      'ml_dsa_65': b64(mlPk),
    },
    'private': {
      'alg': 'Ed25519+ML-DSA-65',
      'ed25519': b64(edKp.privateKey),
      'ml_dsa_65': b64(mlSk),
    },
  };
}

Map<String, dynamic> signHybrid(
  Map<String, dynamic> privateKey,
  Uint8List message,
  String domain,
) {
  final msg = domainMessage(domain, message);
  final edPriv = unb64(privateKey['ed25519'] as String);
  final mlSk = unb64(privateKey['ml_dsa_65'] as String);
  final edSig = _ed.sign(edPriv, msg);
  final mlSig = MlDsa.sign(mlSk, msg, _dsaParams);
  return {
    'alg': 'Ed25519+ML-DSA-65',
    'ed25519': b64(edSig),
    'ml_dsa_65': b64(mlSig),
  };
}

bool verifyHybrid(
  Map<String, dynamic> publicKey,
  Uint8List message,
  String domain,
  Map<String, dynamic> signature,
) {
  if (signature['alg'] != 'Ed25519+ML-DSA-65' ||
      publicKey['alg'] != 'Ed25519+ML-DSA-65') {
    return false;
  }
  try {
    final msg = domainMessage(domain, message);
    final edPub = unb64(publicKey['ed25519'] as String);
    final mlPk = unb64(publicKey['ml_dsa_65'] as String);
    final edSig = unb64(signature['ed25519'] as String);
    final mlSig = unb64(signature['ml_dsa_65'] as String);
    final edOk = _ed.verify(edPub, msg, edSig);
    final mlOk = MlDsa.verify(mlPk, msg, mlSig, _dsaParams);
    return edOk && mlOk;
  } catch (_) {
    return false;
  }
}

String signingKeyFingerprint(Map<String, dynamic> publicKey) =>
    sha256HexOfString(canonicalPublicKey(publicKey));

String canonicalPublicKey(Map<String, dynamic> publicKey) {
  // deterministic key serialization independent of map order
  final keys = publicKey.keys.toList()..sort();
  return keys.map((k) => '$k=${publicKey[k]}').join('|');
}

// ---------------------------------------------------------------------------
// Hybrid KEM: X25519 + ML-KEM-768 -> HKDF-SHA256 -> 32-byte KEK
// ---------------------------------------------------------------------------
const _x = X25519();
final _kem = PqcKem.kyber768;
const _kemInfo = 'invoiceflow-sovereign/hybrid-kem/v1';

Map<String, dynamic> generateKemKeyPair() {
  final xKp = _x.keygen();
  final (mlPk, mlSk) = _kem.generateKeyPair();
  return {
    'alg': 'X25519+ML-KEM-768',
    'public': {
      'alg': 'X25519+ML-KEM-768',
      'x25519': b64(xKp.publicKey),
      'ml_kem_768': b64(mlPk),
    },
    'private': {
      'alg': 'X25519+ML-KEM-768',
      'x25519': b64(xKp.privateKey),
      'ml_kem_768': b64(mlSk),
    },
  };
}

String kemKeyFingerprint(Map<String, dynamic> publicKey) =>
    sha256HexOfString(canonicalPublicKey(publicKey));

Uint8List _deriveKek(List<int> mlKemSecret, List<int> x25519Secret) {
  final ikm = Uint8List.fromList([...mlKemSecret, ...x25519Secret]);
  return hkdf(ikm, info: _kemInfo.codeUnits, keyLength: 32).bytes;
}

/// Wrap a 32-byte DEK to a recipient hybrid KEM public key.
Map<String, dynamic> wrapDek(
  Uint8List dek,
  Map<String, dynamic> recipientPublicKey,
) {
  final eph = _x.keygen();
  final recipientX = unb64(recipientPublicKey['x25519'] as String);
  final xShared = _x.sharedSecret(eph.privateKey, recipientX).bytes;
  final mlPk = unb64(recipientPublicKey['ml_kem_768'] as String);
  final (mlCt, mlShared) = _kem.encapsulate(mlPk);
  final kek = _deriveKek(mlShared, xShared);
  final aes = AES(kek);
  final gcm = aes.gcm();
  final sealed = gcm.seal(dek, aad: 'dek-wrap'.codeUnits);
  aes.dispose();
  return {
    'alg': 'X25519+ML-KEM-768',
    'ephemeral_x25519': b64(eph.publicKey),
    'ml_kem_ciphertext': b64(mlCt),
    'sealed_dek': b64(sealed),
  };
}

/// Unwrap a wrapped DEK using the recipient hybrid KEM private key.
Uint8List unwrapDek(
  Map<String, dynamic> wrapped,
  Map<String, dynamic> recipientPrivateKey,
) {
  if (wrapped['alg'] != 'X25519+ML-KEM-768') {
    throw StateError('Unsupported KEM alg: ${wrapped['alg']}');
  }
  final ephPub = unb64(wrapped['ephemeral_x25519'] as String);
  final xPriv = unb64(recipientPrivateKey['x25519'] as String);
  final xShared = _x.sharedSecret(xPriv, ephPub).bytes;
  final mlCt = unb64(wrapped['ml_kem_ciphertext'] as String);
  final mlSk = unb64(recipientPrivateKey['ml_kem_768'] as String);
  final mlShared = _kem.decapsulate(mlSk, mlCt);
  final kek = _deriveKek(mlShared, xShared);
  final aes = AES(kek);
  final gcm = aes.gcm();
  try {
    return gcm.open(unb64(wrapped['sealed_dek'] as String),
        aad: 'dek-wrap'.codeUnits);
  } finally {
    aes.dispose();
  }
}

// ---------------------------------------------------------------------------
// AES-256-GCM sealed blob helpers (nonce || ciphertext || tag)
// ---------------------------------------------------------------------------
String sealAesGcm(List<int> plaintext, Uint8List dek, {String aad = ''}) {
  final aes = AES(dek);
  final gcm = aes.gcm();
  try {
    final sealed = gcm.seal(plaintext, aad: aad.codeUnits);
    return b64(sealed);
  } finally {
    aes.dispose();
  }
}

Uint8List openAesGcm(String sealedBase64, Uint8List dek, {String aad = ''}) {
  final aes = AES(dek);
  final gcm = aes.gcm();
  try {
    return gcm.open(unb64(sealedBase64), aad: aad.codeUnits);
  } finally {
    aes.dispose();
  }
}

/// Encrypt bytes with a fresh DEK and wrap the DEK to [kemPublicKey].
Map<String, dynamic> encryptArtifact({
  required List<int> plaintext,
  required Map<String, dynamic> kemPublicKey,
  String aad = '',
}) {
  final dek = randomBytes(32);
  final sealed = sealAesGcm(plaintext, dek, aad: aad);
  final wrappedDek = wrapDek(dek, kemPublicKey);
  return {
    'alg': 'AES-256-GCM',
    'nonce': b64(unb64(sealed).sublist(0, 12)),
    'ciphertext': sealed,
    'wrappedDek': wrappedDek,
  };
}

Uint8List decryptArtifact({
  required Map<String, dynamic> artifact,
  required Map<String, dynamic> kemPrivateKey,
  String aad = '',
}) {
  final dek = unwrapDek(
    (artifact['wrappedDek'] ?? artifact['wrappedDekJson']) as Map<String, dynamic>,
    kemPrivateKey,
  );
  return openAesGcm(artifact['ciphertext'] as String, dek, aad: aad);
}
