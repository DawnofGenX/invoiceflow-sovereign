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

abstract class PurchaseOrder
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PurchaseOrder._({
    this.id,
    int? workspaceId,
    required this.poNumber,
    this.vendorName,
    required this.itemsJson,
    required this.totalCents,
    DateTime? createdAt,
  }) : workspaceId = workspaceId ?? 1,
       createdAt = createdAt ?? DateTime.now();

  factory PurchaseOrder({
    int? id,
    int? workspaceId,
    required String poNumber,
    String? vendorName,
    required String itemsJson,
    required int totalCents,
    DateTime? createdAt,
  }) = _PurchaseOrderImpl;

  factory PurchaseOrder.fromJson(Map<String, dynamic> jsonSerialization) {
    return PurchaseOrder(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      poNumber: jsonSerialization['poNumber'] as String,
      vendorName: jsonSerialization['vendorName'] as String?,
      itemsJson: jsonSerialization['itemsJson'] as String,
      totalCents: jsonSerialization['totalCents'] as int,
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

  String poNumber;

  String? vendorName;

  String itemsJson;

  int totalCents;

  DateTime createdAt;

  /// Returns a shallow copy of this [PurchaseOrder]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PurchaseOrder copyWith({
    int? id,
    int? workspaceId,
    String? poNumber,
    String? vendorName,
    String? itemsJson,
    int? totalCents,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PurchaseOrder',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'poNumber': poNumber,
      if (vendorName != null) 'vendorName': vendorName,
      'itemsJson': itemsJson,
      'totalCents': totalCents,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PurchaseOrder',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'poNumber': poNumber,
      if (vendorName != null) 'vendorName': vendorName,
      'itemsJson': itemsJson,
      'totalCents': totalCents,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PurchaseOrderImpl extends PurchaseOrder {
  _PurchaseOrderImpl({
    int? id,
    int? workspaceId,
    required String poNumber,
    String? vendorName,
    required String itemsJson,
    required int totalCents,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         poNumber: poNumber,
         vendorName: vendorName,
         itemsJson: itemsJson,
         totalCents: totalCents,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [PurchaseOrder]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PurchaseOrder copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    String? poNumber,
    Object? vendorName = _Undefined,
    String? itemsJson,
    int? totalCents,
    DateTime? createdAt,
  }) {
    return PurchaseOrder(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      poNumber: poNumber ?? this.poNumber,
      vendorName: vendorName is String? ? vendorName : this.vendorName,
      itemsJson: itemsJson ?? this.itemsJson,
      totalCents: totalCents ?? this.totalCents,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
