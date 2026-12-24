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
import 'invoice_status.dart' as _iat4j3t6;

abstract class Invoice
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Invoice._({
    this.id,
    int? workspaceId,
    required this.invoiceNumber,
    required this.vendorName,
    this.vendorEmail,
    required this.amountCents,
    String? currency,
    this.taxAmountCents,
    this.invoiceDate,
    this.dueDate,
    this.poNumber,
    this.bankName,
    this.bankAccount,
    this.bankAccountLast4,
    this.bankFingerprint,
    this.lineItemsJson,
    this.rawText,
    this.sourceFileName,
    String? documentType,
    _iat4j3t6.InvoiceStatus? status,
    this.extractedFieldsJson,
    this.issuesJson,
    this.brief,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : workspaceId = workspaceId ?? 1,
       currency = currency ?? 'USD',
       documentType = documentType ?? 'invoice',
       status = status ?? _iat4j3t6.InvoiceStatus.pending,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Invoice({
    int? id,
    int? workspaceId,
    required String invoiceNumber,
    required String vendorName,
    String? vendorEmail,
    required int amountCents,
    String? currency,
    int? taxAmountCents,
    DateTime? invoiceDate,
    DateTime? dueDate,
    String? poNumber,
    String? bankName,
    String? bankAccount,
    String? bankAccountLast4,
    String? bankFingerprint,
    String? lineItemsJson,
    String? rawText,
    String? sourceFileName,
    String? documentType,
    _iat4j3t6.InvoiceStatus? status,
    String? extractedFieldsJson,
    String? issuesJson,
    String? brief,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _InvoiceImpl;

  factory Invoice.fromJson(Map<String, dynamic> jsonSerialization) {
    return Invoice(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      invoiceNumber: jsonSerialization['invoiceNumber'] as String,
      vendorName: jsonSerialization['vendorName'] as String,
      vendorEmail: jsonSerialization['vendorEmail'] as String?,
      amountCents: jsonSerialization['amountCents'] as int,
      currency: jsonSerialization['currency'] as String?,
      taxAmountCents: jsonSerialization['taxAmountCents'] as int?,
      invoiceDate: jsonSerialization['invoiceDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['invoiceDate'],
            ),
      dueDate: jsonSerialization['dueDate'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['dueDate']),
      poNumber: jsonSerialization['poNumber'] as String?,
      bankName: jsonSerialization['bankName'] as String?,
      bankAccount: jsonSerialization['bankAccount'] as String?,
      bankAccountLast4: jsonSerialization['bankAccountLast4'] as String?,
      bankFingerprint: jsonSerialization['bankFingerprint'] as String?,
      lineItemsJson: jsonSerialization['lineItemsJson'] as String?,
      rawText: jsonSerialization['rawText'] as String?,
      sourceFileName: jsonSerialization['sourceFileName'] as String?,
      documentType: jsonSerialization['documentType'] as String?,
      status: jsonSerialization['status'] == null
          ? null
          : _iat4j3t6.InvoiceStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      extractedFieldsJson: jsonSerialization['extractedFieldsJson'] as String?,
      issuesJson: jsonSerialization['issuesJson'] as String?,
      brief: jsonSerialization['brief'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int workspaceId;

  String invoiceNumber;

  String vendorName;

  String? vendorEmail;

  int amountCents;

  String currency;

  int? taxAmountCents;

  DateTime? invoiceDate;

  DateTime? dueDate;

  String? poNumber;

  String? bankName;

  String? bankAccount;

  String? bankAccountLast4;

  String? bankFingerprint;

  String? lineItemsJson;

  String? rawText;

  String? sourceFileName;

  String? documentType;

  _iat4j3t6.InvoiceStatus status;

  String? extractedFieldsJson;

  String? issuesJson;

  String? brief;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [Invoice]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Invoice copyWith({
    int? id,
    int? workspaceId,
    String? invoiceNumber,
    String? vendorName,
    String? vendorEmail,
    int? amountCents,
    String? currency,
    int? taxAmountCents,
    DateTime? invoiceDate = const _isc.$UndefinedDateTime(),
    DateTime? dueDate = const _isc.$UndefinedDateTime(),
    String? poNumber,
    String? bankName,
    String? bankAccount,
    String? bankAccountLast4,
    String? bankFingerprint,
    String? lineItemsJson,
    String? rawText,
    String? sourceFileName,
    String? documentType,
    _iat4j3t6.InvoiceStatus? status,
    String? extractedFieldsJson,
    String? issuesJson,
    String? brief,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Invoice',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'invoiceNumber': invoiceNumber,
      'vendorName': vendorName,
      if (vendorEmail != null) 'vendorEmail': vendorEmail,
      'amountCents': amountCents,
      'currency': currency,
      if (taxAmountCents != null) 'taxAmountCents': taxAmountCents,
      if (invoiceDate != null) 'invoiceDate': invoiceDate?.toJson(),
      if (dueDate != null) 'dueDate': dueDate?.toJson(),
      if (poNumber != null) 'poNumber': poNumber,
      if (bankName != null) 'bankName': bankName,
      if (bankAccount != null) 'bankAccount': bankAccount,
      if (bankAccountLast4 != null) 'bankAccountLast4': bankAccountLast4,
      if (bankFingerprint != null) 'bankFingerprint': bankFingerprint,
      if (lineItemsJson != null) 'lineItemsJson': lineItemsJson,
      if (rawText != null) 'rawText': rawText,
      if (sourceFileName != null) 'sourceFileName': sourceFileName,
      if (documentType != null) 'documentType': documentType,
      'status': status.toJson(),
      if (extractedFieldsJson != null)
        'extractedFieldsJson': extractedFieldsJson,
      if (issuesJson != null) 'issuesJson': issuesJson,
      if (brief != null) 'brief': brief,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Invoice',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'invoiceNumber': invoiceNumber,
      'vendorName': vendorName,
      if (vendorEmail != null) 'vendorEmail': vendorEmail,
      'amountCents': amountCents,
      'currency': currency,
      if (taxAmountCents != null) 'taxAmountCents': taxAmountCents,
      if (invoiceDate != null) 'invoiceDate': invoiceDate?.toJson(),
      if (dueDate != null) 'dueDate': dueDate?.toJson(),
      if (poNumber != null) 'poNumber': poNumber,
      if (bankName != null) 'bankName': bankName,
      if (bankAccount != null) 'bankAccount': bankAccount,
      if (bankAccountLast4 != null) 'bankAccountLast4': bankAccountLast4,
      if (bankFingerprint != null) 'bankFingerprint': bankFingerprint,
      if (lineItemsJson != null) 'lineItemsJson': lineItemsJson,
      if (rawText != null) 'rawText': rawText,
      if (sourceFileName != null) 'sourceFileName': sourceFileName,
      if (documentType != null) 'documentType': documentType,
      'status': status.toJson(),
      if (extractedFieldsJson != null)
        'extractedFieldsJson': extractedFieldsJson,
      if (issuesJson != null) 'issuesJson': issuesJson,
      if (brief != null) 'brief': brief,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _InvoiceImpl extends Invoice {
  _InvoiceImpl({
    int? id,
    int? workspaceId,
    required String invoiceNumber,
    required String vendorName,
    String? vendorEmail,
    required int amountCents,
    String? currency,
    int? taxAmountCents,
    DateTime? invoiceDate,
    DateTime? dueDate,
    String? poNumber,
    String? bankName,
    String? bankAccount,
    String? bankAccountLast4,
    String? bankFingerprint,
    String? lineItemsJson,
    String? rawText,
    String? sourceFileName,
    String? documentType,
    _iat4j3t6.InvoiceStatus? status,
    String? extractedFieldsJson,
    String? issuesJson,
    String? brief,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         invoiceNumber: invoiceNumber,
         vendorName: vendorName,
         vendorEmail: vendorEmail,
         amountCents: amountCents,
         currency: currency,
         taxAmountCents: taxAmountCents,
         invoiceDate: invoiceDate,
         dueDate: dueDate,
         poNumber: poNumber,
         bankName: bankName,
         bankAccount: bankAccount,
         bankAccountLast4: bankAccountLast4,
         bankFingerprint: bankFingerprint,
         lineItemsJson: lineItemsJson,
         rawText: rawText,
         sourceFileName: sourceFileName,
         documentType: documentType,
         status: status,
         extractedFieldsJson: extractedFieldsJson,
         issuesJson: issuesJson,
         brief: brief,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Invoice]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Invoice copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    String? invoiceNumber,
    String? vendorName,
    Object? vendorEmail = _Undefined,
    int? amountCents,
    String? currency,
    Object? taxAmountCents = _Undefined,
    DateTime? invoiceDate = const _isc.$UndefinedDateTime(),
    DateTime? dueDate = const _isc.$UndefinedDateTime(),
    Object? poNumber = _Undefined,
    Object? bankName = _Undefined,
    Object? bankAccount = _Undefined,
    Object? bankAccountLast4 = _Undefined,
    Object? bankFingerprint = _Undefined,
    Object? lineItemsJson = _Undefined,
    Object? rawText = _Undefined,
    Object? sourceFileName = _Undefined,
    Object? documentType = _Undefined,
    _iat4j3t6.InvoiceStatus? status,
    Object? extractedFieldsJson = _Undefined,
    Object? issuesJson = _Undefined,
    Object? brief = _Undefined,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Invoice(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      vendorName: vendorName ?? this.vendorName,
      vendorEmail: vendorEmail is String? ? vendorEmail : this.vendorEmail,
      amountCents: amountCents ?? this.amountCents,
      currency: currency ?? this.currency,
      taxAmountCents: taxAmountCents is int?
          ? taxAmountCents
          : this.taxAmountCents,
      invoiceDate: invoiceDate is _isc.UndefinedSentinel
          ? this.invoiceDate
          : invoiceDate,
      dueDate: dueDate is _isc.UndefinedSentinel ? this.dueDate : dueDate,
      poNumber: poNumber is String? ? poNumber : this.poNumber,
      bankName: bankName is String? ? bankName : this.bankName,
      bankAccount: bankAccount is String? ? bankAccount : this.bankAccount,
      bankAccountLast4: bankAccountLast4 is String?
          ? bankAccountLast4
          : this.bankAccountLast4,
      bankFingerprint: bankFingerprint is String?
          ? bankFingerprint
          : this.bankFingerprint,
      lineItemsJson: lineItemsJson is String?
          ? lineItemsJson
          : this.lineItemsJson,
      rawText: rawText is String? ? rawText : this.rawText,
      sourceFileName: sourceFileName is String?
          ? sourceFileName
          : this.sourceFileName,
      documentType: documentType is String? ? documentType : this.documentType,
      status: status ?? this.status,
      extractedFieldsJson: extractedFieldsJson is String?
          ? extractedFieldsJson
          : this.extractedFieldsJson,
      issuesJson: issuesJson is String? ? issuesJson : this.issuesJson,
      brief: brief is String? ? brief : this.brief,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
