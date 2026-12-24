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
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;
import 'invoice_status.dart' as _iat4j3t6;

abstract class Invoice
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['invoiceDate'],
            ),
      dueDate: jsonSerialization['dueDate'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['dueDate']),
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
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = InvoiceTable();

  static const db = InvoiceRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Invoice]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Invoice copyWith({
    int? id,
    int? workspaceId,
    String? invoiceNumber,
    String? vendorName,
    String? vendorEmail,
    int? amountCents,
    String? currency,
    int? taxAmountCents,
    DateTime? invoiceDate = const _is.$UndefinedDateTime(),
    DateTime? dueDate = const _is.$UndefinedDateTime(),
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

  static InvoiceInclude include() {
    return InvoiceInclude._();
  }

  static InvoiceIncludeList includeList({
    _is.WhereExpressionBuilder<InvoiceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<InvoiceTable>? orderBy,
    _is.OrderByListBuilder<InvoiceTable>? orderByList,
    InvoiceInclude? include,
  }) {
    return InvoiceIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Invoice.t),
      orderByList: orderByList?.call(Invoice.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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
    DateTime? invoiceDate = const _is.$UndefinedDateTime(),
    DateTime? dueDate = const _is.$UndefinedDateTime(),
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
      invoiceDate: invoiceDate is _is.UndefinedSentinel
          ? this.invoiceDate
          : invoiceDate,
      dueDate: dueDate is _is.UndefinedSentinel ? this.dueDate : dueDate,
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

class InvoiceUpdateTable extends _is.UpdateTable<InvoiceTable> {
  InvoiceUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<String, String> invoiceNumber(String value) =>
      _is.ColumnValue(
        table.invoiceNumber,
        value,
      );

  _is.ColumnValue<String, String> vendorName(String value) => _is.ColumnValue(
    table.vendorName,
    value,
  );

  _is.ColumnValue<String, String> vendorEmail(String? value) => _is.ColumnValue(
    table.vendorEmail,
    value,
  );

  _is.ColumnValue<int, int> amountCents(int value) => _is.ColumnValue(
    table.amountCents,
    value,
  );

  _is.ColumnValue<String, String> currency(String value) => _is.ColumnValue(
    table.currency,
    value,
  );

  _is.ColumnValue<int, int> taxAmountCents(int? value) => _is.ColumnValue(
    table.taxAmountCents,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> invoiceDate(DateTime? value) =>
      _is.ColumnValue(
        table.invoiceDate,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> dueDate(DateTime? value) =>
      _is.ColumnValue(
        table.dueDate,
        value,
      );

  _is.ColumnValue<String, String> poNumber(String? value) => _is.ColumnValue(
    table.poNumber,
    value,
  );

  _is.ColumnValue<String, String> bankName(String? value) => _is.ColumnValue(
    table.bankName,
    value,
  );

  _is.ColumnValue<String, String> bankAccount(String? value) => _is.ColumnValue(
    table.bankAccount,
    value,
  );

  _is.ColumnValue<String, String> bankAccountLast4(String? value) =>
      _is.ColumnValue(
        table.bankAccountLast4,
        value,
      );

  _is.ColumnValue<String, String> bankFingerprint(String? value) =>
      _is.ColumnValue(
        table.bankFingerprint,
        value,
      );

  _is.ColumnValue<String, String> lineItemsJson(String? value) =>
      _is.ColumnValue(
        table.lineItemsJson,
        value,
      );

  _is.ColumnValue<String, String> rawText(String? value) => _is.ColumnValue(
    table.rawText,
    value,
  );

  _is.ColumnValue<String, String> sourceFileName(String? value) =>
      _is.ColumnValue(
        table.sourceFileName,
        value,
      );

  _is.ColumnValue<String, String> documentType(String? value) =>
      _is.ColumnValue(
        table.documentType,
        value,
      );

  _is.ColumnValue<_iat4j3t6.InvoiceStatus, _iat4j3t6.InvoiceStatus> status(
    _iat4j3t6.InvoiceStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<String, String> extractedFieldsJson(String? value) =>
      _is.ColumnValue(
        table.extractedFieldsJson,
        value,
      );

  _is.ColumnValue<String, String> issuesJson(String? value) => _is.ColumnValue(
    table.issuesJson,
    value,
  );

  _is.ColumnValue<String, String> brief(String? value) => _is.ColumnValue(
    table.brief,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(
        table.updatedAt,
        value,
      );
}

class InvoiceTable extends _is.Table<int?> {
  InvoiceTable({super.tableRelation}) : super(tableName: 'invoice') {
    updateTable = InvoiceUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
      hasDefault: true,
    );
    invoiceNumber = _is.ColumnString(
      'invoiceNumber',
      this,
    );
    vendorName = _is.ColumnString(
      'vendorName',
      this,
    );
    vendorEmail = _is.ColumnString(
      'vendorEmail',
      this,
    );
    amountCents = _is.ColumnInt(
      'amountCents',
      this,
    );
    currency = _is.ColumnString(
      'currency',
      this,
      hasDefault: true,
    );
    taxAmountCents = _is.ColumnInt(
      'taxAmountCents',
      this,
    );
    invoiceDate = _is.ColumnDateTime(
      'invoiceDate',
      this,
    );
    dueDate = _is.ColumnDateTime(
      'dueDate',
      this,
    );
    poNumber = _is.ColumnString(
      'poNumber',
      this,
    );
    bankName = _is.ColumnString(
      'bankName',
      this,
    );
    bankAccount = _is.ColumnString(
      'bankAccount',
      this,
    );
    bankAccountLast4 = _is.ColumnString(
      'bankAccountLast4',
      this,
    );
    bankFingerprint = _is.ColumnString(
      'bankFingerprint',
      this,
    );
    lineItemsJson = _is.ColumnString(
      'lineItemsJson',
      this,
    );
    rawText = _is.ColumnString(
      'rawText',
      this,
    );
    sourceFileName = _is.ColumnString(
      'sourceFileName',
      this,
    );
    documentType = _is.ColumnString(
      'documentType',
      this,
      hasDefault: true,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    extractedFieldsJson = _is.ColumnString(
      'extractedFieldsJson',
      this,
    );
    issuesJson = _is.ColumnString(
      'issuesJson',
      this,
    );
    brief = _is.ColumnString(
      'brief',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    updatedAt = _is.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
  }

  late final InvoiceUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnString invoiceNumber;

  late final _is.ColumnString vendorName;

  late final _is.ColumnString vendorEmail;

  late final _is.ColumnInt amountCents;

  late final _is.ColumnString currency;

  late final _is.ColumnInt taxAmountCents;

  late final _is.ColumnDateTime invoiceDate;

  late final _is.ColumnDateTime dueDate;

  late final _is.ColumnString poNumber;

  late final _is.ColumnString bankName;

  late final _is.ColumnString bankAccount;

  late final _is.ColumnString bankAccountLast4;

  late final _is.ColumnString bankFingerprint;

  late final _is.ColumnString lineItemsJson;

  late final _is.ColumnString rawText;

  late final _is.ColumnString sourceFileName;

  late final _is.ColumnString documentType;

  late final _is.ColumnEnum<_iat4j3t6.InvoiceStatus> status;

  late final _is.ColumnString extractedFieldsJson;

  late final _is.ColumnString issuesJson;

  late final _is.ColumnString brief;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    invoiceNumber,
    vendorName,
    vendorEmail,
    amountCents,
    currency,
    taxAmountCents,
    invoiceDate,
    dueDate,
    poNumber,
    bankName,
    bankAccount,
    bankAccountLast4,
    bankFingerprint,
    lineItemsJson,
    rawText,
    sourceFileName,
    documentType,
    status,
    extractedFieldsJson,
    issuesJson,
    brief,
    createdAt,
    updatedAt,
  ];
}

class InvoiceInclude extends _is.IncludeObject {
  InvoiceInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Invoice.t;
}

class InvoiceIncludeList extends _is.IncludeList {
  InvoiceIncludeList._({
    _is.WhereExpressionBuilder<InvoiceTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Invoice.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Invoice.t;
}

class InvoiceRepository {
  const InvoiceRepository._();

  /// Returns a list of [Invoice]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<Invoice>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<InvoiceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<InvoiceTable>? orderBy,
    _is.OrderByListBuilder<InvoiceTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Invoice>(
      where: where?.call(Invoice.t),
      orderBy: orderBy?.call(Invoice.t),
      orderByList: orderByList?.call(Invoice.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Invoice]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `Invoice.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<Invoice>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<InvoiceTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<InvoiceTable>? orderBy,
    _is.OrderByListBuilder<InvoiceTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Invoice>(
      where: where?.call(Invoice.t),
      orderBy: orderBy?.call(Invoice.t),
      orderByList: orderByList?.call(Invoice.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Invoice] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<Invoice?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<InvoiceTable>? where,
    int? offset,
    _is.OrderByBuilder<InvoiceTable>? orderBy,
    _is.OrderByListBuilder<InvoiceTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Invoice>(
      where: where?.call(Invoice.t),
      orderBy: orderBy?.call(Invoice.t),
      orderByList: orderByList?.call(Invoice.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Invoice] by its [id] or null if no such row exists.
  Future<Invoice?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Invoice>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Invoice]s in the list and returns the inserted rows.
  ///
  /// The returned [Invoice]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Invoice>> insert(
    _is.DatabaseSession session,
    List<Invoice> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Invoice>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Invoice] and returns the inserted row.
  ///
  /// The returned [Invoice] will have its `id` field set.
  Future<Invoice> insertRow(
    _is.DatabaseSession session,
    Invoice row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Invoice>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Invoice]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [Invoice]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Invoice>> upsert(
    _is.DatabaseSession session,
    List<Invoice> rows, {
    required _is.ColumnSelections<InvoiceTable> conflictColumns,
    _is.ColumnSelections<InvoiceTable>? updateColumns,
    _is.WhereExpressionBuilder<InvoiceTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Invoice>(
      rows,
      conflictColumns: conflictColumns(Invoice.t),
      updateColumns: updateColumns?.call(Invoice.t),
      updateWhere: updateWhere?.call(Invoice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Invoice] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [Invoice] will have its `id` field set.
  Future<Invoice?> upsertRow(
    _is.DatabaseSession session,
    Invoice row, {
    required _is.ColumnSelections<InvoiceTable> conflictColumns,
    _is.ColumnSelections<InvoiceTable>? updateColumns,
    _is.WhereExpressionBuilder<InvoiceTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Invoice>(
      row,
      conflictColumns: conflictColumns(Invoice.t),
      updateColumns: updateColumns?.call(Invoice.t),
      updateWhere: updateWhere?.call(Invoice.t),
      transaction: transaction,
    );
  }

  /// Updates all [Invoice]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Invoice>> update(
    _is.DatabaseSession session,
    List<Invoice> rows, {
    _is.ColumnSelections<InvoiceTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Invoice>(
      rows,
      columns: columns?.call(Invoice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Invoice]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Invoice> updateRow(
    _is.DatabaseSession session,
    Invoice row, {
    _is.ColumnSelections<InvoiceTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Invoice>(
      row,
      columns: columns?.call(Invoice.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Invoice] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Invoice?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<InvoiceUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Invoice>(
      id,
      columnValues: columnValues(Invoice.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Invoice]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Invoice>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<InvoiceUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<InvoiceTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<InvoiceTable>? orderBy,
    _is.OrderByListBuilder<InvoiceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Invoice>(
      columnValues: columnValues(Invoice.t.updateTable),
      where: where(Invoice.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Invoice.t),
      orderByList: orderByList?.call(Invoice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Invoice]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Invoice>> delete(
    _is.DatabaseSession session,
    List<Invoice> rows, {
    _is.OrderByBuilder<InvoiceTable>? orderBy,
    _is.OrderByListBuilder<InvoiceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Invoice>(
      rows,
      orderBy: orderBy?.call(Invoice.t),
      orderByList: orderByList?.call(Invoice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Invoice].
  Future<Invoice> deleteRow(
    _is.DatabaseSession session,
    Invoice row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Invoice>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Invoice>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<InvoiceTable> where,
    _is.OrderByBuilder<InvoiceTable>? orderBy,
    _is.OrderByListBuilder<InvoiceTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Invoice>(
      where: where(Invoice.t),
      orderBy: orderBy?.call(Invoice.t),
      orderByList: orderByList?.call(Invoice.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<InvoiceTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Invoice>(
      where: where?.call(Invoice.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Invoice] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<InvoiceTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Invoice>(
      where: where(Invoice.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
