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
import 'bank_baseline_status.dart' as _ictgeqrg;

abstract class Vendor
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Vendor._({
    this.id,
    int? workspaceId,
    required this.name,
    required this.normalizedName,
    this.bankName,
    this.bankAccountLast4,
    this.bankFingerprint,
    _ictgeqrg.BankBaselineStatus? bankBaselineStatus,
    this.bankVerifiedAt,
    bool? isEstablished,
    DateTime? createdAt,
  }) : workspaceId = workspaceId ?? 1,
       bankBaselineStatus =
           bankBaselineStatus ?? _ictgeqrg.BankBaselineStatus.unverified_legacy,
       isEstablished = isEstablished ?? false,
       createdAt = createdAt ?? DateTime.now();

  factory Vendor({
    int? id,
    int? workspaceId,
    required String name,
    required String normalizedName,
    String? bankName,
    String? bankAccountLast4,
    String? bankFingerprint,
    _ictgeqrg.BankBaselineStatus? bankBaselineStatus,
    DateTime? bankVerifiedAt,
    bool? isEstablished,
    DateTime? createdAt,
  }) = _VendorImpl;

  factory Vendor.fromJson(Map<String, dynamic> jsonSerialization) {
    return Vendor(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      name: jsonSerialization['name'] as String,
      normalizedName: jsonSerialization['normalizedName'] as String,
      bankName: jsonSerialization['bankName'] as String?,
      bankAccountLast4: jsonSerialization['bankAccountLast4'] as String?,
      bankFingerprint: jsonSerialization['bankFingerprint'] as String?,
      bankBaselineStatus: jsonSerialization['bankBaselineStatus'] == null
          ? null
          : _ictgeqrg.BankBaselineStatus.fromJson(
              (jsonSerialization['bankBaselineStatus'] as String),
            ),
      bankVerifiedAt: jsonSerialization['bankVerifiedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['bankVerifiedAt'],
            ),
      isEstablished: jsonSerialization['isEstablished'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isEstablished']),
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

  String name;

  String normalizedName;

  String? bankName;

  String? bankAccountLast4;

  String? bankFingerprint;

  _ictgeqrg.BankBaselineStatus bankBaselineStatus;

  DateTime? bankVerifiedAt;

  bool isEstablished;

  DateTime createdAt;

  /// Returns a shallow copy of this [Vendor]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Vendor copyWith({
    int? id,
    int? workspaceId,
    String? name,
    String? normalizedName,
    String? bankName,
    String? bankAccountLast4,
    String? bankFingerprint,
    _ictgeqrg.BankBaselineStatus? bankBaselineStatus,
    DateTime? bankVerifiedAt = const _isc.$UndefinedDateTime(),
    bool? isEstablished,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Vendor',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'name': name,
      'normalizedName': normalizedName,
      if (bankName != null) 'bankName': bankName,
      if (bankAccountLast4 != null) 'bankAccountLast4': bankAccountLast4,
      if (bankFingerprint != null) 'bankFingerprint': bankFingerprint,
      'bankBaselineStatus': bankBaselineStatus.toJson(),
      if (bankVerifiedAt != null) 'bankVerifiedAt': bankVerifiedAt?.toJson(),
      'isEstablished': isEstablished,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Vendor',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'name': name,
      'normalizedName': normalizedName,
      if (bankName != null) 'bankName': bankName,
      if (bankAccountLast4 != null) 'bankAccountLast4': bankAccountLast4,
      if (bankFingerprint != null) 'bankFingerprint': bankFingerprint,
      'bankBaselineStatus': bankBaselineStatus.toJson(),
      if (bankVerifiedAt != null) 'bankVerifiedAt': bankVerifiedAt?.toJson(),
      'isEstablished': isEstablished,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VendorImpl extends Vendor {
  _VendorImpl({
    int? id,
    int? workspaceId,
    required String name,
    required String normalizedName,
    String? bankName,
    String? bankAccountLast4,
    String? bankFingerprint,
    _ictgeqrg.BankBaselineStatus? bankBaselineStatus,
    DateTime? bankVerifiedAt,
    bool? isEstablished,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         name: name,
         normalizedName: normalizedName,
         bankName: bankName,
         bankAccountLast4: bankAccountLast4,
         bankFingerprint: bankFingerprint,
         bankBaselineStatus: bankBaselineStatus,
         bankVerifiedAt: bankVerifiedAt,
         isEstablished: isEstablished,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Vendor]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Vendor copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    String? name,
    String? normalizedName,
    Object? bankName = _Undefined,
    Object? bankAccountLast4 = _Undefined,
    Object? bankFingerprint = _Undefined,
    _ictgeqrg.BankBaselineStatus? bankBaselineStatus,
    DateTime? bankVerifiedAt = const _isc.$UndefinedDateTime(),
    bool? isEstablished,
    DateTime? createdAt,
  }) {
    return Vendor(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      bankName: bankName is String? ? bankName : this.bankName,
      bankAccountLast4: bankAccountLast4 is String?
          ? bankAccountLast4
          : this.bankAccountLast4,
      bankFingerprint: bankFingerprint is String?
          ? bankFingerprint
          : this.bankFingerprint,
      bankBaselineStatus: bankBaselineStatus ?? this.bankBaselineStatus,
      bankVerifiedAt: bankVerifiedAt is _isc.UndefinedSentinel
          ? this.bankVerifiedAt
          : bankVerifiedAt,
      isEstablished: isEstablished ?? this.isEstablished,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
