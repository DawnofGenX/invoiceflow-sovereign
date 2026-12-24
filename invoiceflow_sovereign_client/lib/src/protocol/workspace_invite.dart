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
import 'app_role.dart' as _iiuiw5y4;

abstract class WorkspaceInvite
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  WorkspaceInvite._({
    this.id,
    required this.workspaceId,
    required this.codeHash,
    required this.role,
    required this.createdByUserId,
    DateTime? createdAt,
    required this.expiresAt,
    this.usedAt,
    this.usedByUserId,
    this.revokedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory WorkspaceInvite({
    int? id,
    required int workspaceId,
    required String codeHash,
    required _iiuiw5y4.AppRole role,
    required int createdByUserId,
    DateTime? createdAt,
    required DateTime expiresAt,
    DateTime? usedAt,
    int? usedByUserId,
    DateTime? revokedAt,
  }) = _WorkspaceInviteImpl;

  factory WorkspaceInvite.fromJson(Map<String, dynamic> jsonSerialization) {
    return WorkspaceInvite(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int,
      codeHash: jsonSerialization['codeHash'] as String,
      role: _iiuiw5y4.AppRole.fromJson((jsonSerialization['role'] as String)),
      createdByUserId: jsonSerialization['createdByUserId'] as int,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      expiresAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      usedAt: jsonSerialization['usedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['usedAt']),
      usedByUserId: jsonSerialization['usedByUserId'] as int?,
      revokedAt: jsonSerialization['revokedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['revokedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int workspaceId;

  String codeHash;

  _iiuiw5y4.AppRole role;

  int createdByUserId;

  DateTime createdAt;

  DateTime expiresAt;

  DateTime? usedAt;

  int? usedByUserId;

  DateTime? revokedAt;

  /// Returns a shallow copy of this [WorkspaceInvite]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  WorkspaceInvite copyWith({
    int? id,
    int? workspaceId,
    String? codeHash,
    _iiuiw5y4.AppRole? role,
    int? createdByUserId,
    DateTime? createdAt,
    DateTime? expiresAt,
    DateTime? usedAt = const _isc.$UndefinedDateTime(),
    int? usedByUserId,
    DateTime? revokedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'WorkspaceInvite',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'codeHash': codeHash,
      'role': role.toJson(),
      'createdByUserId': createdByUserId,
      'createdAt': createdAt.toJson(),
      'expiresAt': expiresAt.toJson(),
      if (usedAt != null) 'usedAt': usedAt?.toJson(),
      if (usedByUserId != null) 'usedByUserId': usedByUserId,
      if (revokedAt != null) 'revokedAt': revokedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'WorkspaceInvite',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'codeHash': codeHash,
      'role': role.toJson(),
      'createdByUserId': createdByUserId,
      'createdAt': createdAt.toJson(),
      'expiresAt': expiresAt.toJson(),
      if (usedAt != null) 'usedAt': usedAt?.toJson(),
      if (usedByUserId != null) 'usedByUserId': usedByUserId,
      if (revokedAt != null) 'revokedAt': revokedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WorkspaceInviteImpl extends WorkspaceInvite {
  _WorkspaceInviteImpl({
    int? id,
    required int workspaceId,
    required String codeHash,
    required _iiuiw5y4.AppRole role,
    required int createdByUserId,
    DateTime? createdAt,
    required DateTime expiresAt,
    DateTime? usedAt,
    int? usedByUserId,
    DateTime? revokedAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         codeHash: codeHash,
         role: role,
         createdByUserId: createdByUserId,
         createdAt: createdAt,
         expiresAt: expiresAt,
         usedAt: usedAt,
         usedByUserId: usedByUserId,
         revokedAt: revokedAt,
       );

  /// Returns a shallow copy of this [WorkspaceInvite]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  WorkspaceInvite copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    String? codeHash,
    _iiuiw5y4.AppRole? role,
    int? createdByUserId,
    DateTime? createdAt,
    DateTime? expiresAt,
    DateTime? usedAt = const _isc.$UndefinedDateTime(),
    Object? usedByUserId = _Undefined,
    DateTime? revokedAt = const _isc.$UndefinedDateTime(),
  }) {
    return WorkspaceInvite(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      codeHash: codeHash ?? this.codeHash,
      role: role ?? this.role,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      usedAt: usedAt is _isc.UndefinedSentinel ? this.usedAt : usedAt,
      usedByUserId: usedByUserId is int? ? usedByUserId : this.usedByUserId,
      revokedAt: revokedAt is _isc.UndefinedSentinel
          ? this.revokedAt
          : revokedAt,
    );
  }
}
