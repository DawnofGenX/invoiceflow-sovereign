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

abstract class AppUser
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AppUser._({
    this.id,
    required this.email,
    required this.displayName,
    this.authUserId,
    _iiuiw5y4.AppRole? role,
    bool? active,
    DateTime? createdAt,
  }) : role = role ?? _iiuiw5y4.AppRole.apOperator,
       active = active ?? true,
       createdAt = createdAt ?? DateTime.now();

  factory AppUser({
    int? id,
    required String email,
    required String displayName,
    String? authUserId,
    _iiuiw5y4.AppRole? role,
    bool? active,
    DateTime? createdAt,
  }) = _AppUserImpl;

  factory AppUser.fromJson(Map<String, dynamic> jsonSerialization) {
    return AppUser(
      id: jsonSerialization['id'] as int?,
      email: jsonSerialization['email'] as String,
      displayName: jsonSerialization['displayName'] as String,
      authUserId: jsonSerialization['authUserId'] as String?,
      role: jsonSerialization['role'] == null
          ? null
          : _iiuiw5y4.AppRole.fromJson((jsonSerialization['role'] as String)),
      active: jsonSerialization['active'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['active']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String email;

  String displayName;

  String? authUserId;

  _iiuiw5y4.AppRole role;

  bool active;

  DateTime createdAt;

  /// Returns a shallow copy of this [AppUser]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AppUser copyWith({
    int? id,
    String? email,
    String? displayName,
    String? authUserId,
    _iiuiw5y4.AppRole? role,
    bool? active,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AppUser',
      if (id != null) 'id': id,
      'email': email,
      'displayName': displayName,
      if (authUserId != null) 'authUserId': authUserId,
      'role': role.toJson(),
      'active': active,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AppUser',
      if (id != null) 'id': id,
      'email': email,
      'displayName': displayName,
      if (authUserId != null) 'authUserId': authUserId,
      'role': role.toJson(),
      'active': active,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AppUserImpl extends AppUser {
  _AppUserImpl({
    int? id,
    required String email,
    required String displayName,
    String? authUserId,
    _iiuiw5y4.AppRole? role,
    bool? active,
    DateTime? createdAt,
  }) : super._(
         id: id,
         email: email,
         displayName: displayName,
         authUserId: authUserId,
         role: role,
         active: active,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AppUser]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AppUser copyWith({
    Object? id = _Undefined,
    String? email,
    String? displayName,
    Object? authUserId = _Undefined,
    _iiuiw5y4.AppRole? role,
    bool? active,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id is int? ? id : this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      authUserId: authUserId is String? ? authUserId : this.authUserId,
      role: role ?? this.role,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
