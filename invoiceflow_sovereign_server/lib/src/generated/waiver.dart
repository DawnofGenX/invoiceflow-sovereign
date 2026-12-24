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

abstract class Waiver implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = WaiverTable();

  static const db = WaiverRepository._();

  @override
  int? id;

  int workspaceId;

  int invoiceId;

  String managerEmail;

  String reason;

  String ruleToken;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Waiver]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static WaiverInclude include() {
    return WaiverInclude._();
  }

  static WaiverIncludeList includeList({
    _is.WhereExpressionBuilder<WaiverTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<WaiverTable>? orderBy,
    _is.OrderByListBuilder<WaiverTable>? orderByList,
    WaiverInclude? include,
  }) {
    return WaiverIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Waiver.t),
      orderByList: orderByList?.call(Waiver.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class WaiverUpdateTable extends _is.UpdateTable<WaiverTable> {
  WaiverUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<int, int> invoiceId(int value) => _is.ColumnValue(
    table.invoiceId,
    value,
  );

  _is.ColumnValue<String, String> managerEmail(String value) => _is.ColumnValue(
    table.managerEmail,
    value,
  );

  _is.ColumnValue<String, String> reason(String value) => _is.ColumnValue(
    table.reason,
    value,
  );

  _is.ColumnValue<String, String> ruleToken(String value) => _is.ColumnValue(
    table.ruleToken,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class WaiverTable extends _is.Table<int?> {
  WaiverTable({super.tableRelation}) : super(tableName: 'waiver') {
    updateTable = WaiverUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
      hasDefault: true,
    );
    invoiceId = _is.ColumnInt(
      'invoiceId',
      this,
    );
    managerEmail = _is.ColumnString(
      'managerEmail',
      this,
    );
    reason = _is.ColumnString(
      'reason',
      this,
    );
    ruleToken = _is.ColumnString(
      'ruleToken',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final WaiverUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnInt invoiceId;

  late final _is.ColumnString managerEmail;

  late final _is.ColumnString reason;

  late final _is.ColumnString ruleToken;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    invoiceId,
    managerEmail,
    reason,
    ruleToken,
    createdAt,
  ];
}

class WaiverInclude extends _is.IncludeObject {
  WaiverInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Waiver.t;
}

class WaiverIncludeList extends _is.IncludeList {
  WaiverIncludeList._({
    _is.WhereExpressionBuilder<WaiverTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Waiver.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Waiver.t;
}

class WaiverRepository {
  const WaiverRepository._();

  /// Returns a list of [Waiver]s matching the given query parameters.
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
  Future<List<Waiver>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<WaiverTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<WaiverTable>? orderBy,
    _is.OrderByListBuilder<WaiverTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Waiver>(
      where: where?.call(Waiver.t),
      orderBy: orderBy?.call(Waiver.t),
      orderByList: orderByList?.call(Waiver.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Waiver]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Waiver.t`.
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
  _ida.Stream<List<Waiver>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<WaiverTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<WaiverTable>? orderBy,
    _is.OrderByListBuilder<WaiverTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Waiver>(
      where: where?.call(Waiver.t),
      orderBy: orderBy?.call(Waiver.t),
      orderByList: orderByList?.call(Waiver.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Waiver] matching the given query parameters.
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
  Future<Waiver?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<WaiverTable>? where,
    int? offset,
    _is.OrderByBuilder<WaiverTable>? orderBy,
    _is.OrderByListBuilder<WaiverTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Waiver>(
      where: where?.call(Waiver.t),
      orderBy: orderBy?.call(Waiver.t),
      orderByList: orderByList?.call(Waiver.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Waiver] by its [id] or null if no such row exists.
  Future<Waiver?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Waiver>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Waiver]s in the list and returns the inserted rows.
  ///
  /// The returned [Waiver]s will have their `id` fields set.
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
  Future<List<Waiver>> insert(
    _is.DatabaseSession session,
    List<Waiver> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Waiver>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Waiver] and returns the inserted row.
  ///
  /// The returned [Waiver] will have its `id` field set.
  Future<Waiver> insertRow(
    _is.DatabaseSession session,
    Waiver row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Waiver>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Waiver]s in the list and returns the resulting rows.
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
  /// The returned [Waiver]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Waiver>> upsert(
    _is.DatabaseSession session,
    List<Waiver> rows, {
    required _is.ColumnSelections<WaiverTable> conflictColumns,
    _is.ColumnSelections<WaiverTable>? updateColumns,
    _is.WhereExpressionBuilder<WaiverTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Waiver>(
      rows,
      conflictColumns: conflictColumns(Waiver.t),
      updateColumns: updateColumns?.call(Waiver.t),
      updateWhere: updateWhere?.call(Waiver.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Waiver] and returns the resulting row.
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
  /// The returned [Waiver] will have its `id` field set.
  Future<Waiver?> upsertRow(
    _is.DatabaseSession session,
    Waiver row, {
    required _is.ColumnSelections<WaiverTable> conflictColumns,
    _is.ColumnSelections<WaiverTable>? updateColumns,
    _is.WhereExpressionBuilder<WaiverTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Waiver>(
      row,
      conflictColumns: conflictColumns(Waiver.t),
      updateColumns: updateColumns?.call(Waiver.t),
      updateWhere: updateWhere?.call(Waiver.t),
      transaction: transaction,
    );
  }

  /// Updates all [Waiver]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Waiver>> update(
    _is.DatabaseSession session,
    List<Waiver> rows, {
    _is.ColumnSelections<WaiverTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Waiver>(
      rows,
      columns: columns?.call(Waiver.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Waiver]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Waiver> updateRow(
    _is.DatabaseSession session,
    Waiver row, {
    _is.ColumnSelections<WaiverTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Waiver>(
      row,
      columns: columns?.call(Waiver.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Waiver] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Waiver?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<WaiverUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Waiver>(
      id,
      columnValues: columnValues(Waiver.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Waiver]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Waiver>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<WaiverUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<WaiverTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<WaiverTable>? orderBy,
    _is.OrderByListBuilder<WaiverTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Waiver>(
      columnValues: columnValues(Waiver.t.updateTable),
      where: where(Waiver.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Waiver.t),
      orderByList: orderByList?.call(Waiver.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Waiver]s in the list and returns the deleted rows.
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
  Future<List<Waiver>> delete(
    _is.DatabaseSession session,
    List<Waiver> rows, {
    _is.OrderByBuilder<WaiverTable>? orderBy,
    _is.OrderByListBuilder<WaiverTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Waiver>(
      rows,
      orderBy: orderBy?.call(Waiver.t),
      orderByList: orderByList?.call(Waiver.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Waiver].
  Future<Waiver> deleteRow(
    _is.DatabaseSession session,
    Waiver row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Waiver>(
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
  Future<List<Waiver>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<WaiverTable> where,
    _is.OrderByBuilder<WaiverTable>? orderBy,
    _is.OrderByListBuilder<WaiverTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Waiver>(
      where: where(Waiver.t),
      orderBy: orderBy?.call(Waiver.t),
      orderByList: orderByList?.call(Waiver.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<WaiverTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Waiver>(
      where: where?.call(Waiver.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Waiver] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<WaiverTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Waiver>(
      where: where(Waiver.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
