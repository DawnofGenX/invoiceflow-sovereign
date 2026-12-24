/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class KeyRegistry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  KeyRegistry._({
    this.id,
    int? workspaceId,
    required this.purpose,
    required this.algIds,
    required this.publicKeyBase64,
    required this.keyFingerprint,
    DateTime? createdAt,
  }) : workspaceId = workspaceId ?? 1,
       createdAt = createdAt ?? DateTime.now();

  factory KeyRegistry({
    int? id,
    int? workspaceId,
    required String purpose,
    required String algIds,
    required String publicKeyBase64,
    required String keyFingerprint,
    DateTime? createdAt,
  }) = _KeyRegistryImpl;

  factory KeyRegistry.fromJson(Map<String, dynamic> jsonSerialization) {
    return KeyRegistry(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      purpose: jsonSerialization['purpose'] as String,
      algIds: jsonSerialization['algIds'] as String,
      publicKeyBase64: jsonSerialization['publicKeyBase64'] as String,
      keyFingerprint: jsonSerialization['keyFingerprint'] as String,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int workspaceId;

  String purpose;

  String algIds;

  String publicKeyBase64;

  String keyFingerprint;

  DateTime createdAt;

  /// Returns a shallow copy of this [KeyRegistry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  KeyRegistry copyWith({
    int? id,
    int? workspaceId,
    String? purpose,
    String? algIds,
    String? publicKeyBase64,
    String? keyFingerprint,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'KeyRegistry',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'purpose': purpose,
      'algIds': algIds,
      'publicKeyBase64': publicKeyBase64,
      'keyFingerprint': keyFingerprint,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'KeyRegistry',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'purpose': purpose,
      'algIds': algIds,
      'publicKeyBase64': publicKeyBase64,
      'keyFingerprint': keyFingerprint,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _KeyRegistryImpl extends KeyRegistry {
  _KeyRegistryImpl({
    int? id,
    int? workspaceId,
    required String purpose,
    required String algIds,
    required String publicKeyBase64,
    required String keyFingerprint,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         purpose: purpose,
         algIds: algIds,
         publicKeyBase64: publicKeyBase64,
         keyFingerprint: keyFingerprint,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [KeyRegistry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  KeyRegistry copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    String? purpose,
    String? algIds,
    String? publicKeyBase64,
    String? keyFingerprint,
    DateTime? createdAt,
  }) {
    return KeyRegistry(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      purpose: purpose ?? this.purpose,
      algIds: algIds ?? this.algIds,
      publicKeyBase64: publicKeyBase64 ?? this.publicKeyBase64,
      keyFingerprint: keyFingerprint ?? this.keyFingerprint,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
