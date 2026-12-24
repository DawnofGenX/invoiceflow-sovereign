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

abstract class ApprovalRule
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ApprovalRule._({
    this.id,
    int? workspaceId,
    required this.name,
    required this.ruleToken,
    required this.minAmountCents,
    this.maxAmountCents,
    required this.approverRole,
    required this.priority,
    bool? active,
  }) : workspaceId = workspaceId ?? 1,
       active = active ?? true;

  factory ApprovalRule({
    int? id,
    int? workspaceId,
    required String name,
    required String ruleToken,
    required int minAmountCents,
    int? maxAmountCents,
    required String approverRole,
    required int priority,
    bool? active,
  }) = _ApprovalRuleImpl;

  factory ApprovalRule.fromJson(Map<String, dynamic> jsonSerialization) {
    return ApprovalRule(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      name: jsonSerialization['name'] as String,
      ruleToken: jsonSerialization['ruleToken'] as String,
      minAmountCents: jsonSerialization['minAmountCents'] as int,
      maxAmountCents: jsonSerialization['maxAmountCents'] as int?,
      approverRole: jsonSerialization['approverRole'] as String,
      priority: jsonSerialization['priority'] as int,
      active: jsonSerialization['active'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['active']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int workspaceId;

  String name;

  String ruleToken;

  int minAmountCents;

  int? maxAmountCents;

  String approverRole;

  int priority;

  bool active;

  /// Returns a shallow copy of this [ApprovalRule]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ApprovalRule copyWith({
    int? id,
    int? workspaceId,
    String? name,
    String? ruleToken,
    int? minAmountCents,
    int? maxAmountCents,
    String? approverRole,
    int? priority,
    bool? active,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ApprovalRule',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'name': name,
      'ruleToken': ruleToken,
      'minAmountCents': minAmountCents,
      if (maxAmountCents != null) 'maxAmountCents': maxAmountCents,
      'approverRole': approverRole,
      'priority': priority,
      'active': active,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ApprovalRule',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'name': name,
      'ruleToken': ruleToken,
      'minAmountCents': minAmountCents,
      if (maxAmountCents != null) 'maxAmountCents': maxAmountCents,
      'approverRole': approverRole,
      'priority': priority,
      'active': active,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ApprovalRuleImpl extends ApprovalRule {
  _ApprovalRuleImpl({
    int? id,
    int? workspaceId,
    required String name,
    required String ruleToken,
    required int minAmountCents,
    int? maxAmountCents,
    required String approverRole,
    required int priority,
    bool? active,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         name: name,
         ruleToken: ruleToken,
         minAmountCents: minAmountCents,
         maxAmountCents: maxAmountCents,
         approverRole: approverRole,
         priority: priority,
         active: active,
       );

  /// Returns a shallow copy of this [ApprovalRule]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ApprovalRule copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    String? name,
    String? ruleToken,
    int? minAmountCents,
    Object? maxAmountCents = _Undefined,
    String? approverRole,
    int? priority,
    bool? active,
  }) {
    return ApprovalRule(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      name: name ?? this.name,
      ruleToken: ruleToken ?? this.ruleToken,
      minAmountCents: minAmountCents ?? this.minAmountCents,
      maxAmountCents: maxAmountCents is int?
          ? maxAmountCents
          : this.maxAmountCents,
      approverRole: approverRole ?? this.approverRole,
      priority: priority ?? this.priority,
      active: active ?? this.active,
    );
  }
}
