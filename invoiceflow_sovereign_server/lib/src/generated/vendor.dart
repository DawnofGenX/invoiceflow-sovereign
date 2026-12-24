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
import 'bank_baseline_status.dart' as _ictgeqrg;

abstract class Vendor implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['bankVerifiedAt'],
            ),
      isEstablished: jsonSerialization['isEstablished'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['isEstablished']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = VendorTable();

  static const db = VendorRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Vendor]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Vendor copyWith({
    int? id,
    int? workspaceId,
    String? name,
    String? normalizedName,
    String? bankName,
    String? bankAccountLast4,
    String? bankFingerprint,
    _ictgeqrg.BankBaselineStatus? bankBaselineStatus,
    DateTime? bankVerifiedAt = const _is.$UndefinedDateTime(),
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

  static VendorInclude include() {
    return VendorInclude._();
  }

  static VendorIncludeList includeList({
    _is.WhereExpressionBuilder<VendorTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VendorTable>? orderBy,
    _is.OrderByListBuilder<VendorTable>? orderByList,
    VendorInclude? include,
  }) {
    return VendorIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Vendor.t),
      orderByList: orderByList?.call(Vendor.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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
    DateTime? bankVerifiedAt = const _is.$UndefinedDateTime(),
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
      bankVerifiedAt: bankVerifiedAt is _is.UndefinedSentinel
          ? this.bankVerifiedAt
          : bankVerifiedAt,
      isEstablished: isEstablished ?? this.isEstablished,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class VendorUpdateTable extends _is.UpdateTable<VendorTable> {
  VendorUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> normalizedName(String value) =>
      _is.ColumnValue(
        table.normalizedName,
        value,
      );

  _is.ColumnValue<String, String> bankName(String? value) => _is.ColumnValue(
    table.bankName,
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

  _is.ColumnValue<_ictgeqrg.BankBaselineStatus, _ictgeqrg.BankBaselineStatus>
  bankBaselineStatus(_ictgeqrg.BankBaselineStatus value) => _is.ColumnValue(
    table.bankBaselineStatus,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> bankVerifiedAt(DateTime? value) =>
      _is.ColumnValue(
        table.bankVerifiedAt,
        value,
      );

  _is.ColumnValue<bool, bool> isEstablished(bool value) => _is.ColumnValue(
    table.isEstablished,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class VendorTable extends _is.Table<int?> {
  VendorTable({super.tableRelation}) : super(tableName: 'vendor') {
    updateTable = VendorUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
      hasDefault: true,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    normalizedName = _is.ColumnString(
      'normalizedName',
      this,
    );
    bankName = _is.ColumnString(
      'bankName',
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
    bankBaselineStatus = _is.ColumnEnum(
      'bankBaselineStatus',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    bankVerifiedAt = _is.ColumnDateTime(
      'bankVerifiedAt',
      this,
    );
    isEstablished = _is.ColumnBool(
      'isEstablished',
      this,
      hasDefault: true,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final VendorUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnString name;

  late final _is.ColumnString normalizedName;

  late final _is.ColumnString bankName;

  late final _is.ColumnString bankAccountLast4;

  late final _is.ColumnString bankFingerprint;

  late final _is.ColumnEnum<_ictgeqrg.BankBaselineStatus> bankBaselineStatus;

  late final _is.ColumnDateTime bankVerifiedAt;

  late final _is.ColumnBool isEstablished;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    name,
    normalizedName,
    bankName,
    bankAccountLast4,
    bankFingerprint,
    bankBaselineStatus,
    bankVerifiedAt,
    isEstablished,
    createdAt,
  ];
}

class VendorInclude extends _is.IncludeObject {
  VendorInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Vendor.t;
}

class VendorIncludeList extends _is.IncludeList {
  VendorIncludeList._({
    _is.WhereExpressionBuilder<VendorTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Vendor.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Vendor.t;
}

class VendorRepository {
  const VendorRepository._();

  /// Returns a list of [Vendor]s matching the given query parameters.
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
  Future<List<Vendor>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VendorTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VendorTable>? orderBy,
    _is.OrderByListBuilder<VendorTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Vendor>(
      where: where?.call(Vendor.t),
      orderBy: orderBy?.call(Vendor.t),
      orderByList: orderByList?.call(Vendor.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Vendor]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Vendor.t`.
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
  _ida.Stream<List<Vendor>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VendorTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VendorTable>? orderBy,
    _is.OrderByListBuilder<VendorTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Vendor>(
      where: where?.call(Vendor.t),
      orderBy: orderBy?.call(Vendor.t),
      orderByList: orderByList?.call(Vendor.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Vendor] matching the given query parameters.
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
  Future<Vendor?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VendorTable>? where,
    int? offset,
    _is.OrderByBuilder<VendorTable>? orderBy,
    _is.OrderByListBuilder<VendorTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Vendor>(
      where: where?.call(Vendor.t),
      orderBy: orderBy?.call(Vendor.t),
      orderByList: orderByList?.call(Vendor.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Vendor] by its [id] or null if no such row exists.
  Future<Vendor?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Vendor>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Vendor]s in the list and returns the inserted rows.
  ///
  /// The returned [Vendor]s will have their `id` fields set.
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
  Future<List<Vendor>> insert(
    _is.DatabaseSession session,
    List<Vendor> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Vendor>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Vendor] and returns the inserted row.
  ///
  /// The returned [Vendor] will have its `id` field set.
  Future<Vendor> insertRow(
    _is.DatabaseSession session,
    Vendor row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Vendor>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Vendor]s in the list and returns the resulting rows.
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
  /// The returned [Vendor]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Vendor>> upsert(
    _is.DatabaseSession session,
    List<Vendor> rows, {
    required _is.ColumnSelections<VendorTable> conflictColumns,
    _is.ColumnSelections<VendorTable>? updateColumns,
    _is.WhereExpressionBuilder<VendorTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Vendor>(
      rows,
      conflictColumns: conflictColumns(Vendor.t),
      updateColumns: updateColumns?.call(Vendor.t),
      updateWhere: updateWhere?.call(Vendor.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Vendor] and returns the resulting row.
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
  /// The returned [Vendor] will have its `id` field set.
  Future<Vendor?> upsertRow(
    _is.DatabaseSession session,
    Vendor row, {
    required _is.ColumnSelections<VendorTable> conflictColumns,
    _is.ColumnSelections<VendorTable>? updateColumns,
    _is.WhereExpressionBuilder<VendorTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Vendor>(
      row,
      conflictColumns: conflictColumns(Vendor.t),
      updateColumns: updateColumns?.call(Vendor.t),
      updateWhere: updateWhere?.call(Vendor.t),
      transaction: transaction,
    );
  }

  /// Updates all [Vendor]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Vendor>> update(
    _is.DatabaseSession session,
    List<Vendor> rows, {
    _is.ColumnSelections<VendorTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Vendor>(
      rows,
      columns: columns?.call(Vendor.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Vendor]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Vendor> updateRow(
    _is.DatabaseSession session,
    Vendor row, {
    _is.ColumnSelections<VendorTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Vendor>(
      row,
      columns: columns?.call(Vendor.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Vendor] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Vendor?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<VendorUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Vendor>(
      id,
      columnValues: columnValues(Vendor.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Vendor]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Vendor>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<VendorUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<VendorTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<VendorTable>? orderBy,
    _is.OrderByListBuilder<VendorTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Vendor>(
      columnValues: columnValues(Vendor.t.updateTable),
      where: where(Vendor.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Vendor.t),
      orderByList: orderByList?.call(Vendor.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Vendor]s in the list and returns the deleted rows.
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
  Future<List<Vendor>> delete(
    _is.DatabaseSession session,
    List<Vendor> rows, {
    _is.OrderByBuilder<VendorTable>? orderBy,
    _is.OrderByListBuilder<VendorTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Vendor>(
      rows,
      orderBy: orderBy?.call(Vendor.t),
      orderByList: orderByList?.call(Vendor.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Vendor].
  Future<Vendor> deleteRow(
    _is.DatabaseSession session,
    Vendor row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Vendor>(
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
  Future<List<Vendor>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<VendorTable> where,
    _is.OrderByBuilder<VendorTable>? orderBy,
    _is.OrderByListBuilder<VendorTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Vendor>(
      where: where(Vendor.t),
      orderBy: orderBy?.call(Vendor.t),
      orderByList: orderByList?.call(Vendor.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<VendorTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Vendor>(
      where: where?.call(Vendor.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Vendor] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<VendorTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Vendor>(
      where: where(Vendor.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
