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

abstract class AuditEntry
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AuditEntry._({
    this.id,
    int? workspaceId,
    required this.seq,
    this.invoiceId,
    required this.actor,
    this.actorRole,
    required this.action,
    required this.reasoning,
    required this.confidence,
    this.ruleFired,
    this.inputSnapshot,
    this.outputSnapshot,
    int? durationMs,
    required this.prevHash,
    required this.entryHash,
    this.signatureJson,
    DateTime? createdAt,
  }) : workspaceId = workspaceId ?? 1,
       durationMs = durationMs ?? 0,
       createdAt = createdAt ?? DateTime.now();

  factory AuditEntry({
    int? id,
    int? workspaceId,
    required int seq,
    int? invoiceId,
    required String actor,
    String? actorRole,
    required String action,
    required String reasoning,
    required double confidence,
    String? ruleFired,
    String? inputSnapshot,
    String? outputSnapshot,
    int? durationMs,
    required String prevHash,
    required String entryHash,
    String? signatureJson,
    DateTime? createdAt,
  }) = _AuditEntryImpl;

  factory AuditEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return AuditEntry(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      seq: jsonSerialization['seq'] as int,
      invoiceId: jsonSerialization['invoiceId'] as int?,
      actor: jsonSerialization['actor'] as String,
      actorRole: jsonSerialization['actorRole'] as String?,
      action: jsonSerialization['action'] as String,
      reasoning: jsonSerialization['reasoning'] as String,
      confidence: (jsonSerialization['confidence'] as num).toDouble(),
      ruleFired: jsonSerialization['ruleFired'] as String?,
      inputSnapshot: jsonSerialization['inputSnapshot'] as String?,
      outputSnapshot: jsonSerialization['outputSnapshot'] as String?,
      durationMs: jsonSerialization['durationMs'] as int?,
      prevHash: jsonSerialization['prevHash'] as String,
      entryHash: jsonSerialization['entryHash'] as String,
      signatureJson: jsonSerialization['signatureJson'] as String?,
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

  int seq;

  int? invoiceId;

  String actor;

  String? actorRole;

  String action;

  String reasoning;

  double confidence;

  String? ruleFired;

  String? inputSnapshot;

  String? outputSnapshot;

  int durationMs;

  String prevHash;

  String entryHash;

  String? signatureJson;

  DateTime createdAt;

  /// Returns a shallow copy of this [AuditEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AuditEntry copyWith({
    int? id,
    int? workspaceId,
    int? seq,
    int? invoiceId,
    String? actor,
    String? actorRole,
    String? action,
    String? reasoning,
    double? confidence,
    String? ruleFired,
    String? inputSnapshot,
    String? outputSnapshot,
    int? durationMs,
    String? prevHash,
    String? entryHash,
    String? signatureJson,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AuditEntry',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'seq': seq,
      if (invoiceId != null) 'invoiceId': invoiceId,
      'actor': actor,
      if (actorRole != null) 'actorRole': actorRole,
      'action': action,
      'reasoning': reasoning,
      'confidence': confidence,
      if (ruleFired != null) 'ruleFired': ruleFired,
      if (inputSnapshot != null) 'inputSnapshot': inputSnapshot,
      if (outputSnapshot != null) 'outputSnapshot': outputSnapshot,
      'durationMs': durationMs,
      'prevHash': prevHash,
      'entryHash': entryHash,
      if (signatureJson != null) 'signatureJson': signatureJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AuditEntry',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'seq': seq,
      if (invoiceId != null) 'invoiceId': invoiceId,
      'actor': actor,
      if (actorRole != null) 'actorRole': actorRole,
      'action': action,
      'reasoning': reasoning,
      'confidence': confidence,
      if (ruleFired != null) 'ruleFired': ruleFired,
      if (inputSnapshot != null) 'inputSnapshot': inputSnapshot,
      if (outputSnapshot != null) 'outputSnapshot': outputSnapshot,
      'durationMs': durationMs,
      'prevHash': prevHash,
      'entryHash': entryHash,
      if (signatureJson != null) 'signatureJson': signatureJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AuditEntryImpl extends AuditEntry {
  _AuditEntryImpl({
    int? id,
    int? workspaceId,
    required int seq,
    int? invoiceId,
    required String actor,
    String? actorRole,
    required String action,
    required String reasoning,
    required double confidence,
    String? ruleFired,
    String? inputSnapshot,
    String? outputSnapshot,
    int? durationMs,
    required String prevHash,
    required String entryHash,
    String? signatureJson,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         seq: seq,
         invoiceId: invoiceId,
         actor: actor,
         actorRole: actorRole,
         action: action,
         reasoning: reasoning,
         confidence: confidence,
         ruleFired: ruleFired,
         inputSnapshot: inputSnapshot,
         outputSnapshot: outputSnapshot,
         durationMs: durationMs,
         prevHash: prevHash,
         entryHash: entryHash,
         signatureJson: signatureJson,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AuditEntry]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AuditEntry copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    int? seq,
    Object? invoiceId = _Undefined,
    String? actor,
    Object? actorRole = _Undefined,
    String? action,
    String? reasoning,
    double? confidence,
    Object? ruleFired = _Undefined,
    Object? inputSnapshot = _Undefined,
    Object? outputSnapshot = _Undefined,
    int? durationMs,
    String? prevHash,
    String? entryHash,
    Object? signatureJson = _Undefined,
    DateTime? createdAt,
  }) {
    return AuditEntry(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      seq: seq ?? this.seq,
      invoiceId: invoiceId is int? ? invoiceId : this.invoiceId,
      actor: actor ?? this.actor,
      actorRole: actorRole is String? ? actorRole : this.actorRole,
      action: action ?? this.action,
      reasoning: reasoning ?? this.reasoning,
      confidence: confidence ?? this.confidence,
      ruleFired: ruleFired is String? ? ruleFired : this.ruleFired,
      inputSnapshot: inputSnapshot is String?
          ? inputSnapshot
          : this.inputSnapshot,
      outputSnapshot: outputSnapshot is String?
          ? outputSnapshot
          : this.outputSnapshot,
      durationMs: durationMs ?? this.durationMs,
      prevHash: prevHash ?? this.prevHash,
      entryHash: entryHash ?? this.entryHash,
      signatureJson: signatureJson is String?
          ? signatureJson
          : this.signatureJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
