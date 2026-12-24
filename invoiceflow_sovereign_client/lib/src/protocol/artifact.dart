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

abstract class Artifact
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Artifact._({
    this.id,
    int? workspaceId,
    this.invoiceId,
    this.exportId,
    required this.kind,
    this.fileName,
    String? aeadAlg,
    required this.nonceBase64,
    required this.ciphertextBase64,
    required this.wrappedDekJson,
    DateTime? createdAt,
  }) : workspaceId = workspaceId ?? 1,
       aeadAlg = aeadAlg ?? 'AES-256-GCM',
       createdAt = createdAt ?? DateTime.now();

  factory Artifact({
    int? id,
    int? workspaceId,
    int? invoiceId,
    int? exportId,
    required String kind,
    String? fileName,
    String? aeadAlg,
    required String nonceBase64,
    required String ciphertextBase64,
    required String wrappedDekJson,
    DateTime? createdAt,
  }) = _ArtifactImpl;

  factory Artifact.fromJson(Map<String, dynamic> jsonSerialization) {
    return Artifact(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      invoiceId: jsonSerialization['invoiceId'] as int?,
      exportId: jsonSerialization['exportId'] as int?,
      kind: jsonSerialization['kind'] as String,
      fileName: jsonSerialization['fileName'] as String?,
      aeadAlg: jsonSerialization['aeadAlg'] as String?,
      nonceBase64: jsonSerialization['nonceBase64'] as String,
      ciphertextBase64: jsonSerialization['ciphertextBase64'] as String,
      wrappedDekJson: jsonSerialization['wrappedDekJson'] as String,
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

  int? invoiceId;

  int? exportId;

  String kind;

  String? fileName;

  String aeadAlg;

  String nonceBase64;

  String ciphertextBase64;

  String wrappedDekJson;

  DateTime createdAt;

  /// Returns a shallow copy of this [Artifact]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Artifact copyWith({
    int? id,
    int? workspaceId,
    int? invoiceId,
    int? exportId,
    String? kind,
    String? fileName,
    String? aeadAlg,
    String? nonceBase64,
    String? ciphertextBase64,
    String? wrappedDekJson,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Artifact',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      if (invoiceId != null) 'invoiceId': invoiceId,
      if (exportId != null) 'exportId': exportId,
      'kind': kind,
      if (fileName != null) 'fileName': fileName,
      'aeadAlg': aeadAlg,
      'nonceBase64': nonceBase64,
      'ciphertextBase64': ciphertextBase64,
      'wrappedDekJson': wrappedDekJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Artifact',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      if (invoiceId != null) 'invoiceId': invoiceId,
      if (exportId != null) 'exportId': exportId,
      'kind': kind,
      if (fileName != null) 'fileName': fileName,
      'aeadAlg': aeadAlg,
      'nonceBase64': nonceBase64,
      'ciphertextBase64': ciphertextBase64,
      'wrappedDekJson': wrappedDekJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ArtifactImpl extends Artifact {
  _ArtifactImpl({
    int? id,
    int? workspaceId,
    int? invoiceId,
    int? exportId,
    required String kind,
    String? fileName,
    String? aeadAlg,
    required String nonceBase64,
    required String ciphertextBase64,
    required String wrappedDekJson,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         invoiceId: invoiceId,
         exportId: exportId,
         kind: kind,
         fileName: fileName,
         aeadAlg: aeadAlg,
         nonceBase64: nonceBase64,
         ciphertextBase64: ciphertextBase64,
         wrappedDekJson: wrappedDekJson,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Artifact]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Artifact copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    Object? invoiceId = _Undefined,
    Object? exportId = _Undefined,
    String? kind,
    Object? fileName = _Undefined,
    String? aeadAlg,
    String? nonceBase64,
    String? ciphertextBase64,
    String? wrappedDekJson,
    DateTime? createdAt,
  }) {
    return Artifact(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      invoiceId: invoiceId is int? ? invoiceId : this.invoiceId,
      exportId: exportId is int? ? exportId : this.exportId,
      kind: kind ?? this.kind,
      fileName: fileName is String? ? fileName : this.fileName,
      aeadAlg: aeadAlg ?? this.aeadAlg,
      nonceBase64: nonceBase64 ?? this.nonceBase64,
      ciphertextBase64: ciphertextBase64 ?? this.ciphertextBase64,
      wrappedDekJson: wrappedDekJson ?? this.wrappedDekJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
