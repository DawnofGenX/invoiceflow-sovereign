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
import 'approval_status.dart' as _iavug3by;

abstract class ApprovalRequest
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ApprovalRequest._({
    this.id,
    int? workspaceId,
    required this.invoiceId,
    required this.ruleToken,
    required this.requiredRole,
    _iavug3by.ApprovalStatus? status,
    this.decidedBy,
    this.reason,
    DateTime? createdAt,
    this.decidedAt,
  }) : workspaceId = workspaceId ?? 1,
       status = status ?? _iavug3by.ApprovalStatus.pending,
       createdAt = createdAt ?? DateTime.now();

  factory ApprovalRequest({
    int? id,
    int? workspaceId,
    required int invoiceId,
    required String ruleToken,
    required String requiredRole,
    _iavug3by.ApprovalStatus? status,
    String? decidedBy,
    String? reason,
    DateTime? createdAt,
    DateTime? decidedAt,
  }) = _ApprovalRequestImpl;

  factory ApprovalRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return ApprovalRequest(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      invoiceId: jsonSerialization['invoiceId'] as int,
      ruleToken: jsonSerialization['ruleToken'] as String,
      requiredRole: jsonSerialization['requiredRole'] as String,
      status: jsonSerialization['status'] == null
          ? null
          : _iavug3by.ApprovalStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      decidedBy: jsonSerialization['decidedBy'] as String?,
      reason: jsonSerialization['reason'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      decidedAt: jsonSerialization['decidedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['decidedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int workspaceId;

  int invoiceId;

  String ruleToken;

  String requiredRole;

  _iavug3by.ApprovalStatus status;

  String? decidedBy;

  String? reason;

  DateTime createdAt;

  DateTime? decidedAt;

  /// Returns a shallow copy of this [ApprovalRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ApprovalRequest copyWith({
    int? id,
    int? workspaceId,
    int? invoiceId,
    String? ruleToken,
    String? requiredRole,
    _iavug3by.ApprovalStatus? status,
    String? decidedBy,
    String? reason,
    DateTime? createdAt,
    DateTime? decidedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ApprovalRequest',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'invoiceId': invoiceId,
      'ruleToken': ruleToken,
      'requiredRole': requiredRole,
      'status': status.toJson(),
      if (decidedBy != null) 'decidedBy': decidedBy,
      if (reason != null) 'reason': reason,
      'createdAt': createdAt.toJson(),
      if (decidedAt != null) 'decidedAt': decidedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ApprovalRequest',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'invoiceId': invoiceId,
      'ruleToken': ruleToken,
      'requiredRole': requiredRole,
      'status': status.toJson(),
      if (decidedBy != null) 'decidedBy': decidedBy,
      if (reason != null) 'reason': reason,
      'createdAt': createdAt.toJson(),
      if (decidedAt != null) 'decidedAt': decidedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ApprovalRequestImpl extends ApprovalRequest {
  _ApprovalRequestImpl({
    int? id,
    int? workspaceId,
    required int invoiceId,
    required String ruleToken,
    required String requiredRole,
    _iavug3by.ApprovalStatus? status,
    String? decidedBy,
    String? reason,
    DateTime? createdAt,
    DateTime? decidedAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         invoiceId: invoiceId,
         ruleToken: ruleToken,
         requiredRole: requiredRole,
         status: status,
         decidedBy: decidedBy,
         reason: reason,
         createdAt: createdAt,
         decidedAt: decidedAt,
       );

  /// Returns a shallow copy of this [ApprovalRequest]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ApprovalRequest copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    int? invoiceId,
    String? ruleToken,
    String? requiredRole,
    _iavug3by.ApprovalStatus? status,
    Object? decidedBy = _Undefined,
    Object? reason = _Undefined,
    DateTime? createdAt,
    DateTime? decidedAt = const _isc.$UndefinedDateTime(),
  }) {
    return ApprovalRequest(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      invoiceId: invoiceId ?? this.invoiceId,
      ruleToken: ruleToken ?? this.ruleToken,
      requiredRole: requiredRole ?? this.requiredRole,
      status: status ?? this.status,
      decidedBy: decidedBy is String? ? decidedBy : this.decidedBy,
      reason: reason is String? ? reason : this.reason,
      createdAt: createdAt ?? this.createdAt,
      decidedAt: decidedAt is _isc.UndefinedSentinel
          ? this.decidedAt
          : decidedAt,
    );
  }
}
