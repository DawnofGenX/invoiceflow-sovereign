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

abstract class AuthSession
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AuthSession._({
    this.id,
    required this.tokenHash,
    required this.userId,
    this.workspaceId,
    required this.expiresAt,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory AuthSession({
    int? id,
    required String tokenHash,
    required int userId,
    int? workspaceId,
    required DateTime expiresAt,
    DateTime? createdAt,
  }) = _AuthSessionImpl;

  factory AuthSession.fromJson(Map<String, dynamic> jsonSerialization) {
    return AuthSession(
      id: jsonSerialization['id'] as int?,
      tokenHash: jsonSerialization['tokenHash'] as String,
      userId: jsonSerialization['userId'] as int,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      expiresAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String tokenHash;

  int userId;

  int? workspaceId;

  DateTime expiresAt;

  DateTime createdAt;

  /// Returns a shallow copy of this [AuthSession]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AuthSession copyWith({
    int? id,
    String? tokenHash,
    int? userId,
    int? workspaceId,
    DateTime? expiresAt,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AuthSession',
      if (id != null) 'id': id,
      'tokenHash': tokenHash,
      'userId': userId,
      if (workspaceId != null) 'workspaceId': workspaceId,
      'expiresAt': expiresAt.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AuthSession',
      if (id != null) 'id': id,
      'tokenHash': tokenHash,
      'userId': userId,
      if (workspaceId != null) 'workspaceId': workspaceId,
      'expiresAt': expiresAt.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AuthSessionImpl extends AuthSession {
  _AuthSessionImpl({
    int? id,
    required String tokenHash,
    required int userId,
    int? workspaceId,
    required DateTime expiresAt,
    DateTime? createdAt,
  }) : super._(
         id: id,
         tokenHash: tokenHash,
         userId: userId,
         workspaceId: workspaceId,
         expiresAt: expiresAt,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AuthSession]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AuthSession copyWith({
    Object? id = _Undefined,
    String? tokenHash,
    int? userId,
    Object? workspaceId = _Undefined,
    DateTime? expiresAt,
    DateTime? createdAt,
  }) {
    return AuthSession(
      id: id is int? ? id : this.id,
      tokenHash: tokenHash ?? this.tokenHash,
      userId: userId ?? this.userId,
      workspaceId: workspaceId is int? ? workspaceId : this.workspaceId,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
