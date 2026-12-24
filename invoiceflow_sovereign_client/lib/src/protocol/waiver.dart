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

abstract class Waiver
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Waiver._({
    this.id,
    int? workspaceId,
    required this.invoiceId,
    required this.managerEmail,
    required this.reason,
    required this.ruleToken,
    DateTime? createdAt,
  }) : workspaceId = workspaceId ?? 1,
       createdAt = createdAt ?? DateTime.now();

  factory Waiver({
    int? id,
    int? workspaceId,
    required int invoiceId,
    required String managerEmail,
    required String reason,
    required String ruleToken,
    DateTime? createdAt,
  }) = _WaiverImpl;

  factory Waiver.fromJson(Map<String, dynamic> jsonSerialization) {
    return Waiver(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      invoiceId: jsonSerialization['invoiceId'] as int,
      managerEmail: jsonSerialization['managerEmail'] as String,
      reason: jsonSerialization['reason'] as String,
      ruleToken: jsonSerialization['ruleToken'] as String,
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

  int invoiceId;

  String managerEmail;

  String reason;

  String ruleToken;

  DateTime createdAt;

  /// Returns a shallow copy of this [Waiver]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Waiver copyWith({
    int? id,
    int? workspaceId,
    int? invoiceId,
    String? managerEmail,
    String? reason,
    String? ruleToken,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Waiver',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'invoiceId': invoiceId,
      'managerEmail': managerEmail,
      'reason': reason,
      'ruleToken': ruleToken,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Waiver',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'invoiceId': invoiceId,
      'managerEmail': managerEmail,
      'reason': reason,
      'ruleToken': ruleToken,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _WaiverImpl extends Waiver {
  _WaiverImpl({
    int? id,
    int? workspaceId,
    required int invoiceId,
    required String managerEmail,
    required String reason,
    required String ruleToken,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         invoiceId: invoiceId,
         managerEmail: managerEmail,
         reason: reason,
         ruleToken: ruleToken,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Waiver]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Waiver copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    int? invoiceId,
    String? managerEmail,
    String? reason,
    String? ruleToken,
    DateTime? createdAt,
  }) {
    return Waiver(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      invoiceId: invoiceId ?? this.invoiceId,
      managerEmail: managerEmail ?? this.managerEmail,
      reason: reason ?? this.reason,
      ruleToken: ruleToken ?? this.ruleToken,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
