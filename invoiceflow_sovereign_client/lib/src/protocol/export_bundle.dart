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

abstract class ExportBundle
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ExportBundle._({
    this.id,
    int? workspaceId,
    required this.scope,
    this.invoiceId,
    required this.manifestJson,
    required this.wrappedKeysJson,
    required this.signatureJson,
    required this.checksum,
    required this.createdBy,
    DateTime? createdAt,
  }) : workspaceId = workspaceId ?? 1,
       createdAt = createdAt ?? DateTime.now();

  factory ExportBundle({
    int? id,
    int? workspaceId,
    required String scope,
    int? invoiceId,
    required String manifestJson,
    required String wrappedKeysJson,
    required String signatureJson,
    required String checksum,
    required String createdBy,
    DateTime? createdAt,
  }) = _ExportBundleImpl;

  factory ExportBundle.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExportBundle(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      scope: jsonSerialization['scope'] as String,
      invoiceId: jsonSerialization['invoiceId'] as int?,
      manifestJson: jsonSerialization['manifestJson'] as String,
      wrappedKeysJson: jsonSerialization['wrappedKeysJson'] as String,
      signatureJson: jsonSerialization['signatureJson'] as String,
      checksum: jsonSerialization['checksum'] as String,
      createdBy: jsonSerialization['createdBy'] as String,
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

  String scope;

  int? invoiceId;

  String manifestJson;

  String wrappedKeysJson;

  String signatureJson;

  String checksum;

  String createdBy;

  DateTime createdAt;

  /// Returns a shallow copy of this [ExportBundle]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ExportBundle copyWith({
    int? id,
    int? workspaceId,
    String? scope,
    int? invoiceId,
    String? manifestJson,
    String? wrappedKeysJson,
    String? signatureJson,
    String? checksum,
    String? createdBy,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ExportBundle',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'scope': scope,
      if (invoiceId != null) 'invoiceId': invoiceId,
      'manifestJson': manifestJson,
      'wrappedKeysJson': wrappedKeysJson,
      'signatureJson': signatureJson,
      'checksum': checksum,
      'createdBy': createdBy,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ExportBundle',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'scope': scope,
      if (invoiceId != null) 'invoiceId': invoiceId,
      'manifestJson': manifestJson,
      'wrappedKeysJson': wrappedKeysJson,
      'signatureJson': signatureJson,
      'checksum': checksum,
      'createdBy': createdBy,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExportBundleImpl extends ExportBundle {
  _ExportBundleImpl({
    int? id,
    int? workspaceId,
    required String scope,
    int? invoiceId,
    required String manifestJson,
    required String wrappedKeysJson,
    required String signatureJson,
    required String checksum,
    required String createdBy,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         scope: scope,
         invoiceId: invoiceId,
         manifestJson: manifestJson,
         wrappedKeysJson: wrappedKeysJson,
         signatureJson: signatureJson,
         checksum: checksum,
         createdBy: createdBy,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ExportBundle]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ExportBundle copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    String? scope,
    Object? invoiceId = _Undefined,
    String? manifestJson,
    String? wrappedKeysJson,
    String? signatureJson,
    String? checksum,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return ExportBundle(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      scope: scope ?? this.scope,
      invoiceId: invoiceId is int? ? invoiceId : this.invoiceId,
      manifestJson: manifestJson ?? this.manifestJson,
      wrappedKeysJson: wrappedKeysJson ?? this.wrappedKeysJson,
      signatureJson: signatureJson ?? this.signatureJson,
      checksum: checksum ?? this.checksum,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
