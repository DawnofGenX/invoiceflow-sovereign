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

abstract class LedgerCheckpoint
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LedgerCheckpoint._({
    this.id,
    int? workspaceId,
    required this.headSeq,
    required this.headEntryHash,
    required this.scope,
    required this.signatureJson,
    required this.publicKeyIdsJson,
    DateTime? signedAt,
  }) : workspaceId = workspaceId ?? 1,
       signedAt = signedAt ?? DateTime.now();

  factory LedgerCheckpoint({
    int? id,
    int? workspaceId,
    required int headSeq,
    required String headEntryHash,
    required String scope,
    required String signatureJson,
    required String publicKeyIdsJson,
    DateTime? signedAt,
  }) = _LedgerCheckpointImpl;

  factory LedgerCheckpoint.fromJson(Map<String, dynamic> jsonSerialization) {
    return LedgerCheckpoint(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      headSeq: jsonSerialization['headSeq'] as int,
      headEntryHash: jsonSerialization['headEntryHash'] as String,
      scope: jsonSerialization['scope'] as String,
      signatureJson: jsonSerialization['signatureJson'] as String,
      publicKeyIdsJson: jsonSerialization['publicKeyIdsJson'] as String,
      signedAt: jsonSerialization['signedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['signedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int workspaceId;

  int headSeq;

  String headEntryHash;

  String scope;

  String signatureJson;

  String publicKeyIdsJson;

  DateTime signedAt;

  /// Returns a shallow copy of this [LedgerCheckpoint]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LedgerCheckpoint copyWith({
    int? id,
    int? workspaceId,
    int? headSeq,
    String? headEntryHash,
    String? scope,
    String? signatureJson,
    String? publicKeyIdsJson,
    DateTime? signedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LedgerCheckpoint',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'headSeq': headSeq,
      'headEntryHash': headEntryHash,
      'scope': scope,
      'signatureJson': signatureJson,
      'publicKeyIdsJson': publicKeyIdsJson,
      'signedAt': signedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LedgerCheckpoint',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'headSeq': headSeq,
      'headEntryHash': headEntryHash,
      'scope': scope,
      'signatureJson': signatureJson,
      'publicKeyIdsJson': publicKeyIdsJson,
      'signedAt': signedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LedgerCheckpointImpl extends LedgerCheckpoint {
  _LedgerCheckpointImpl({
    int? id,
    int? workspaceId,
    required int headSeq,
    required String headEntryHash,
    required String scope,
    required String signatureJson,
    required String publicKeyIdsJson,
    DateTime? signedAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         headSeq: headSeq,
         headEntryHash: headEntryHash,
         scope: scope,
         signatureJson: signatureJson,
         publicKeyIdsJson: publicKeyIdsJson,
         signedAt: signedAt,
       );

  /// Returns a shallow copy of this [LedgerCheckpoint]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LedgerCheckpoint copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    int? headSeq,
    String? headEntryHash,
    String? scope,
    String? signatureJson,
    String? publicKeyIdsJson,
    DateTime? signedAt,
  }) {
    return LedgerCheckpoint(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      headSeq: headSeq ?? this.headSeq,
      headEntryHash: headEntryHash ?? this.headEntryHash,
      scope: scope ?? this.scope,
      signatureJson: signatureJson ?? this.signatureJson,
      publicKeyIdsJson: publicKeyIdsJson ?? this.publicKeyIdsJson,
      signedAt: signedAt ?? this.signedAt,
    );
  }
}
