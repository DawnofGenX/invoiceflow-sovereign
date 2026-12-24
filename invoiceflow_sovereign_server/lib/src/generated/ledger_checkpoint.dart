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

abstract class LedgerCheckpoint
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  LedgerCheckpoint._({
    this.id,
    int? workspaceId,
    required this.headSeq,
    required this.headEntryHash,
    required this.scope,
    required this.signatureJson,
    required this.publicKeyIdsJson,
    DateTime? signedAt,
  }) : workspaceId = workspaceId ?? 1,
       signedAt = signedAt ?? DateTime.now();

  factory LedgerCheckpoint({
    int? id,
    int? workspaceId,
    required int headSeq,
    required String headEntryHash,
    required String scope,
    required String signatureJson,
    required String publicKeyIdsJson,
    DateTime? signedAt,
  }) = _LedgerCheckpointImpl;

  factory LedgerCheckpoint.fromJson(Map<String, dynamic> jsonSerialization) {
    return LedgerCheckpoint(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      headSeq: jsonSerialization['headSeq'] as int,
      headEntryHash: jsonSerialization['headEntryHash'] as String,
      scope: jsonSerialization['scope'] as String,
      signatureJson: jsonSerialization['signatureJson'] as String,
      publicKeyIdsJson: jsonSerialization['publicKeyIdsJson'] as String,
      signedAt: jsonSerialization['signedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['signedAt']),
    );
  }

  static final t = LedgerCheckpointTable();

  static const db = LedgerCheckpointRepository._();

  @override
  int? id;

  int workspaceId;

  int headSeq;

  String headEntryHash;

  String scope;

  String signatureJson;

  String publicKeyIdsJson;

  DateTime signedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [LedgerCheckpoint]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  LedgerCheckpoint copyWith({
    int? id,
    int? workspaceId,
    int? headSeq,
    String? headEntryHash,
    String? scope,
    String? signatureJson,
    String? publicKeyIdsJson,
    DateTime? signedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LedgerCheckpoint',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'headSeq': headSeq,
      'headEntryHash': headEntryHash,
      'scope': scope,
      'signatureJson': signatureJson,
      'publicKeyIdsJson': publicKeyIdsJson,
      'signedAt': signedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LedgerCheckpoint',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'headSeq': headSeq,
      'headEntryHash': headEntryHash,
      'scope': scope,
      'signatureJson': signatureJson,
      'publicKeyIdsJson': publicKeyIdsJson,
      'signedAt': signedAt.toJson(),
    };
  }

  static LedgerCheckpointInclude include() {
    return LedgerCheckpointInclude._();
  }

  static LedgerCheckpointIncludeList includeList({
    _is.WhereExpressionBuilder<LedgerCheckpointTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LedgerCheckpointTable>? orderBy,
    _is.OrderByListBuilder<LedgerCheckpointTable>? orderByList,
    LedgerCheckpointInclude? include,
  }) {
    return LedgerCheckpointIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LedgerCheckpoint.t),
      orderByList: orderByList?.call(LedgerCheckpoint.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LedgerCheckpointImpl extends LedgerCheckpoint {
  _LedgerCheckpointImpl({
    int? id,
    int? workspaceId,
    required int headSeq,
    required String headEntryHash,
    required String scope,
    required String signatureJson,
    required String publicKeyIdsJson,
    DateTime? signedAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         headSeq: headSeq,
         headEntryHash: headEntryHash,
         scope: scope,
         signatureJson: signatureJson,
         publicKeyIdsJson: publicKeyIdsJson,
         signedAt: signedAt,
       );

  /// Returns a shallow copy of this [LedgerCheckpoint]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  LedgerCheckpoint copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    int? headSeq,
    String? headEntryHash,
    String? scope,
    String? signatureJson,
    String? publicKeyIdsJson,
    DateTime? signedAt,
  }) {
    return LedgerCheckpoint(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      headSeq: headSeq ?? this.headSeq,
      headEntryHash: headEntryHash ?? this.headEntryHash,
      scope: scope ?? this.scope,
      signatureJson: signatureJson ?? this.signatureJson,
      publicKeyIdsJson: publicKeyIdsJson ?? this.publicKeyIdsJson,
      signedAt: signedAt ?? this.signedAt,
    );
  }
}

class LedgerCheckpointUpdateTable
    extends _is.UpdateTable<LedgerCheckpointTable> {
  LedgerCheckpointUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<int, int> headSeq(int value) => _is.ColumnValue(
    table.headSeq,
    value,
  );

  _is.ColumnValue<String, String> headEntryHash(String value) =>
      _is.ColumnValue(
        table.headEntryHash,
        value,
      );

  _is.ColumnValue<String, String> scope(String value) => _is.ColumnValue(
    table.scope,
    value,
  );

  _is.ColumnValue<String, String> signatureJson(String value) =>
      _is.ColumnValue(
        table.signatureJson,
        value,
      );

  _is.ColumnValue<String, String> publicKeyIdsJson(String value) =>
      _is.ColumnValue(
        table.publicKeyIdsJson,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> signedAt(DateTime value) =>
      _is.ColumnValue(
        table.signedAt,
        value,
      );
}

class LedgerCheckpointTable extends _is.Table<int?> {
  LedgerCheckpointTable({super.tableRelation})
    : super(tableName: 'ledger_checkpoint') {
    updateTable = LedgerCheckpointUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
      hasDefault: true,
    );
    headSeq = _is.ColumnInt(
      'headSeq',
      this,
    );
    headEntryHash = _is.ColumnString(
      'headEntryHash',
      this,
    );
    scope = _is.ColumnString(
      'scope',
      this,
    );
    signatureJson = _is.ColumnString(
      'signatureJson',
      this,
    );
    publicKeyIdsJson = _is.ColumnString(
      'publicKeyIdsJson',
      this,
    );
    signedAt = _is.ColumnDateTime(
      'signedAt',
      this,
      hasDefault: true,
    );
  }

  late final LedgerCheckpointUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnInt headSeq;

  late final _is.ColumnString headEntryHash;

  late final _is.ColumnString scope;

  late final _is.ColumnString signatureJson;

  late final _is.ColumnString publicKeyIdsJson;

  late final _is.ColumnDateTime signedAt;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    headSeq,
    headEntryHash,
    scope,
    signatureJson,
    publicKeyIdsJson,
    signedAt,
  ];
}

class LedgerCheckpointInclude extends _is.IncludeObject {
  LedgerCheckpointInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => LedgerCheckpoint.t;
}

class LedgerCheckpointIncludeList extends _is.IncludeList {
  LedgerCheckpointIncludeList._({
    _is.WhereExpressionBuilder<LedgerCheckpointTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(LedgerCheckpoint.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => LedgerCheckpoint.t;
}

class LedgerCheckpointRepository {
  const LedgerCheckpointRepository._();

  /// Returns a list of [LedgerCheckpoint]s matching the given query parameters.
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
  Future<List<LedgerCheckpoint>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LedgerCheckpointTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LedgerCheckpointTable>? orderBy,
    _is.OrderByListBuilder<LedgerCheckpointTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<LedgerCheckpoint>(
      where: where?.call(LedgerCheckpoint.t),
      orderBy: orderBy?.call(LedgerCheckpoint.t),
      orderByList: orderByList?.call(LedgerCheckpoint.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [LedgerCheckpoint]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `LedgerCheckpoint.t`.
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
  _ida.Stream<List<LedgerCheckpoint>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LedgerCheckpointTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LedgerCheckpointTable>? orderBy,
    _is.OrderByListBuilder<LedgerCheckpointTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<LedgerCheckpoint>(
      where: where?.call(LedgerCheckpoint.t),
      orderBy: orderBy?.call(LedgerCheckpoint.t),
      orderByList: orderByList?.call(LedgerCheckpoint.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [LedgerCheckpoint] matching the given query parameters.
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
  Future<LedgerCheckpoint?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LedgerCheckpointTable>? where,
    int? offset,
    _is.OrderByBuilder<LedgerCheckpointTable>? orderBy,
    _is.OrderByListBuilder<LedgerCheckpointTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<LedgerCheckpoint>(
      where: where?.call(LedgerCheckpoint.t),
      orderBy: orderBy?.call(LedgerCheckpoint.t),
      orderByList: orderByList?.call(LedgerCheckpoint.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [LedgerCheckpoint] by its [id] or null if no such row exists.
  Future<LedgerCheckpoint?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<LedgerCheckpoint>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [LedgerCheckpoint]s in the list and returns the inserted rows.
  ///
  /// The returned [LedgerCheckpoint]s will have their `id` fields set.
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
  Future<List<LedgerCheckpoint>> insert(
    _is.DatabaseSession session,
    List<LedgerCheckpoint> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<LedgerCheckpoint>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [LedgerCheckpoint] and returns the inserted row.
  ///
  /// The returned [LedgerCheckpoint] will have its `id` field set.
  Future<LedgerCheckpoint> insertRow(
    _is.DatabaseSession session,
    LedgerCheckpoint row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<LedgerCheckpoint>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [LedgerCheckpoint]s in the list and returns the resulting rows.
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
  /// The returned [LedgerCheckpoint]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LedgerCheckpoint>> upsert(
    _is.DatabaseSession session,
    List<LedgerCheckpoint> rows, {
    required _is.ColumnSelections<LedgerCheckpointTable> conflictColumns,
    _is.ColumnSelections<LedgerCheckpointTable>? updateColumns,
    _is.WhereExpressionBuilder<LedgerCheckpointTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<LedgerCheckpoint>(
      rows,
      conflictColumns: conflictColumns(LedgerCheckpoint.t),
      updateColumns: updateColumns?.call(LedgerCheckpoint.t),
      updateWhere: updateWhere?.call(LedgerCheckpoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [LedgerCheckpoint] and returns the resulting row.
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
  /// The returned [LedgerCheckpoint] will have its `id` field set.
  Future<LedgerCheckpoint?> upsertRow(
    _is.DatabaseSession session,
    LedgerCheckpoint row, {
    required _is.ColumnSelections<LedgerCheckpointTable> conflictColumns,
    _is.ColumnSelections<LedgerCheckpointTable>? updateColumns,
    _is.WhereExpressionBuilder<LedgerCheckpointTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<LedgerCheckpoint>(
      row,
      conflictColumns: conflictColumns(LedgerCheckpoint.t),
      updateColumns: updateColumns?.call(LedgerCheckpoint.t),
      updateWhere: updateWhere?.call(LedgerCheckpoint.t),
      transaction: transaction,
    );
  }

  /// Updates all [LedgerCheckpoint]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LedgerCheckpoint>> update(
    _is.DatabaseSession session,
    List<LedgerCheckpoint> rows, {
    _is.ColumnSelections<LedgerCheckpointTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<LedgerCheckpoint>(
      rows,
      columns: columns?.call(LedgerCheckpoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [LedgerCheckpoint]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<LedgerCheckpoint> updateRow(
    _is.DatabaseSession session,
    LedgerCheckpoint row, {
    _is.ColumnSelections<LedgerCheckpointTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<LedgerCheckpoint>(
      row,
      columns: columns?.call(LedgerCheckpoint.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LedgerCheckpoint] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<LedgerCheckpoint?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<LedgerCheckpointUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<LedgerCheckpoint>(
      id,
      columnValues: columnValues(LedgerCheckpoint.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [LedgerCheckpoint]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LedgerCheckpoint>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<LedgerCheckpointUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<LedgerCheckpointTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LedgerCheckpointTable>? orderBy,
    _is.OrderByListBuilder<LedgerCheckpointTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<LedgerCheckpoint>(
      columnValues: columnValues(LedgerCheckpoint.t.updateTable),
      where: where(LedgerCheckpoint.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LedgerCheckpoint.t),
      orderByList: orderByList?.call(LedgerCheckpoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [LedgerCheckpoint]s in the list and returns the deleted rows.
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
  Future<List<LedgerCheckpoint>> delete(
    _is.DatabaseSession session,
    List<LedgerCheckpoint> rows, {
    _is.OrderByBuilder<LedgerCheckpointTable>? orderBy,
    _is.OrderByListBuilder<LedgerCheckpointTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<LedgerCheckpoint>(
      rows,
      orderBy: orderBy?.call(LedgerCheckpoint.t),
      orderByList: orderByList?.call(LedgerCheckpoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [LedgerCheckpoint].
  Future<LedgerCheckpoint> deleteRow(
    _is.DatabaseSession session,
    LedgerCheckpoint row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<LedgerCheckpoint>(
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
  Future<List<LedgerCheckpoint>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<LedgerCheckpointTable> where,
    _is.OrderByBuilder<LedgerCheckpointTable>? orderBy,
    _is.OrderByListBuilder<LedgerCheckpointTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<LedgerCheckpoint>(
      where: where(LedgerCheckpoint.t),
      orderBy: orderBy?.call(LedgerCheckpoint.t),
      orderByList: orderByList?.call(LedgerCheckpoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LedgerCheckpointTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<LedgerCheckpoint>(
      where: where?.call(LedgerCheckpoint.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [LedgerCheckpoint] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<LedgerCheckpointTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<LedgerCheckpoint>(
      where: where(LedgerCheckpoint.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
