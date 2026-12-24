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

abstract class ExportBundle
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ExportBundle._({
    this.id,
    int? workspaceId,
    required this.scope,
    this.invoiceId,
    required this.manifestJson,
    required this.wrappedKeysJson,
    required this.signatureJson,
    required this.checksum,
    required this.createdBy,
    DateTime? createdAt,
  }) : workspaceId = workspaceId ?? 1,
       createdAt = createdAt ?? DateTime.now();

  factory ExportBundle({
    int? id,
    int? workspaceId,
    required String scope,
    int? invoiceId,
    required String manifestJson,
    required String wrappedKeysJson,
    required String signatureJson,
    required String checksum,
    required String createdBy,
    DateTime? createdAt,
  }) = _ExportBundleImpl;

  factory ExportBundle.fromJson(Map<String, dynamic> jsonSerialization) {
    return ExportBundle(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      scope: jsonSerialization['scope'] as String,
      invoiceId: jsonSerialization['invoiceId'] as int?,
      manifestJson: jsonSerialization['manifestJson'] as String,
      wrappedKeysJson: jsonSerialization['wrappedKeysJson'] as String,
      signatureJson: jsonSerialization['signatureJson'] as String,
      checksum: jsonSerialization['checksum'] as String,
      createdBy: jsonSerialization['createdBy'] as String,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = ExportBundleTable();

  static const db = ExportBundleRepository._();

  @override
  int? id;

  int workspaceId;

  String scope;

  int? invoiceId;

  String manifestJson;

  String wrappedKeysJson;

  String signatureJson;

  String checksum;

  String createdBy;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ExportBundle]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ExportBundle copyWith({
    int? id,
    int? workspaceId,
    String? scope,
    int? invoiceId,
    String? manifestJson,
    String? wrappedKeysJson,
    String? signatureJson,
    String? checksum,
    String? createdBy,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ExportBundle',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'scope': scope,
      if (invoiceId != null) 'invoiceId': invoiceId,
      'manifestJson': manifestJson,
      'wrappedKeysJson': wrappedKeysJson,
      'signatureJson': signatureJson,
      'checksum': checksum,
      'createdBy': createdBy,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ExportBundle',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'scope': scope,
      if (invoiceId != null) 'invoiceId': invoiceId,
      'manifestJson': manifestJson,
      'wrappedKeysJson': wrappedKeysJson,
      'signatureJson': signatureJson,
      'checksum': checksum,
      'createdBy': createdBy,
      'createdAt': createdAt.toJson(),
    };
  }

  static ExportBundleInclude include() {
    return ExportBundleInclude._();
  }

  static ExportBundleIncludeList includeList({
    _is.WhereExpressionBuilder<ExportBundleTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExportBundleTable>? orderBy,
    _is.OrderByListBuilder<ExportBundleTable>? orderByList,
    ExportBundleInclude? include,
  }) {
    return ExportBundleIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExportBundle.t),
      orderByList: orderByList?.call(ExportBundle.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExportBundleImpl extends ExportBundle {
  _ExportBundleImpl({
    int? id,
    int? workspaceId,
    required String scope,
    int? invoiceId,
    required String manifestJson,
    required String wrappedKeysJson,
    required String signatureJson,
    required String checksum,
    required String createdBy,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         scope: scope,
         invoiceId: invoiceId,
         manifestJson: manifestJson,
         wrappedKeysJson: wrappedKeysJson,
         signatureJson: signatureJson,
         checksum: checksum,
         createdBy: createdBy,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ExportBundle]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ExportBundle copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    String? scope,
    Object? invoiceId = _Undefined,
    String? manifestJson,
    String? wrappedKeysJson,
    String? signatureJson,
    String? checksum,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return ExportBundle(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      scope: scope ?? this.scope,
      invoiceId: invoiceId is int? ? invoiceId : this.invoiceId,
      manifestJson: manifestJson ?? this.manifestJson,
      wrappedKeysJson: wrappedKeysJson ?? this.wrappedKeysJson,
      signatureJson: signatureJson ?? this.signatureJson,
      checksum: checksum ?? this.checksum,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class ExportBundleUpdateTable extends _is.UpdateTable<ExportBundleTable> {
  ExportBundleUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<String, String> scope(String value) => _is.ColumnValue(
    table.scope,
    value,
  );

  _is.ColumnValue<int, int> invoiceId(int? value) => _is.ColumnValue(
    table.invoiceId,
    value,
  );

  _is.ColumnValue<String, String> manifestJson(String value) => _is.ColumnValue(
    table.manifestJson,
    value,
  );

  _is.ColumnValue<String, String> wrappedKeysJson(String value) =>
      _is.ColumnValue(
        table.wrappedKeysJson,
        value,
      );

  _is.ColumnValue<String, String> signatureJson(String value) =>
      _is.ColumnValue(
        table.signatureJson,
        value,
      );

  _is.ColumnValue<String, String> checksum(String value) => _is.ColumnValue(
    table.checksum,
    value,
  );

  _is.ColumnValue<String, String> createdBy(String value) => _is.ColumnValue(
    table.createdBy,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class ExportBundleTable extends _is.Table<int?> {
  ExportBundleTable({super.tableRelation}) : super(tableName: 'export_bundle') {
    updateTable = ExportBundleUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
      hasDefault: true,
    );
    scope = _is.ColumnString(
      'scope',
      this,
    );
    invoiceId = _is.ColumnInt(
      'invoiceId',
      this,
    );
    manifestJson = _is.ColumnString(
      'manifestJson',
      this,
    );
    wrappedKeysJson = _is.ColumnString(
      'wrappedKeysJson',
      this,
    );
    signatureJson = _is.ColumnString(
      'signatureJson',
      this,
    );
    checksum = _is.ColumnString(
      'checksum',
      this,
    );
    createdBy = _is.ColumnString(
      'createdBy',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final ExportBundleUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnString scope;

  late final _is.ColumnInt invoiceId;

  late final _is.ColumnString manifestJson;

  late final _is.ColumnString wrappedKeysJson;

  late final _is.ColumnString signatureJson;

  late final _is.ColumnString checksum;

  late final _is.ColumnString createdBy;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    scope,
    invoiceId,
    manifestJson,
    wrappedKeysJson,
    signatureJson,
    checksum,
    createdBy,
    createdAt,
  ];
}

class ExportBundleInclude extends _is.IncludeObject {
  ExportBundleInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ExportBundle.t;
}

class ExportBundleIncludeList extends _is.IncludeList {
  ExportBundleIncludeList._({
    _is.WhereExpressionBuilder<ExportBundleTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ExportBundle.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ExportBundle.t;
}

class ExportBundleRepository {
  const ExportBundleRepository._();

  /// Returns a list of [ExportBundle]s matching the given query parameters.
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
  Future<List<ExportBundle>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExportBundleTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExportBundleTable>? orderBy,
    _is.OrderByListBuilder<ExportBundleTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ExportBundle>(
      where: where?.call(ExportBundle.t),
      orderBy: orderBy?.call(ExportBundle.t),
      orderByList: orderByList?.call(ExportBundle.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ExportBundle]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ExportBundle.t`.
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
  _ida.Stream<List<ExportBundle>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExportBundleTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExportBundleTable>? orderBy,
    _is.OrderByListBuilder<ExportBundleTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ExportBundle>(
      where: where?.call(ExportBundle.t),
      orderBy: orderBy?.call(ExportBundle.t),
      orderByList: orderByList?.call(ExportBundle.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ExportBundle] matching the given query parameters.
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
  Future<ExportBundle?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExportBundleTable>? where,
    int? offset,
    _is.OrderByBuilder<ExportBundleTable>? orderBy,
    _is.OrderByListBuilder<ExportBundleTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ExportBundle>(
      where: where?.call(ExportBundle.t),
      orderBy: orderBy?.call(ExportBundle.t),
      orderByList: orderByList?.call(ExportBundle.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ExportBundle] by its [id] or null if no such row exists.
  Future<ExportBundle?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ExportBundle>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ExportBundle]s in the list and returns the inserted rows.
  ///
  /// The returned [ExportBundle]s will have their `id` fields set.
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
  Future<List<ExportBundle>> insert(
    _is.DatabaseSession session,
    List<ExportBundle> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ExportBundle>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ExportBundle] and returns the inserted row.
  ///
  /// The returned [ExportBundle] will have its `id` field set.
  Future<ExportBundle> insertRow(
    _is.DatabaseSession session,
    ExportBundle row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ExportBundle>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ExportBundle]s in the list and returns the resulting rows.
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
  /// The returned [ExportBundle]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExportBundle>> upsert(
    _is.DatabaseSession session,
    List<ExportBundle> rows, {
    required _is.ColumnSelections<ExportBundleTable> conflictColumns,
    _is.ColumnSelections<ExportBundleTable>? updateColumns,
    _is.WhereExpressionBuilder<ExportBundleTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ExportBundle>(
      rows,
      conflictColumns: conflictColumns(ExportBundle.t),
      updateColumns: updateColumns?.call(ExportBundle.t),
      updateWhere: updateWhere?.call(ExportBundle.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ExportBundle] and returns the resulting row.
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
  /// The returned [ExportBundle] will have its `id` field set.
  Future<ExportBundle?> upsertRow(
    _is.DatabaseSession session,
    ExportBundle row, {
    required _is.ColumnSelections<ExportBundleTable> conflictColumns,
    _is.ColumnSelections<ExportBundleTable>? updateColumns,
    _is.WhereExpressionBuilder<ExportBundleTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ExportBundle>(
      row,
      conflictColumns: conflictColumns(ExportBundle.t),
      updateColumns: updateColumns?.call(ExportBundle.t),
      updateWhere: updateWhere?.call(ExportBundle.t),
      transaction: transaction,
    );
  }

  /// Updates all [ExportBundle]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExportBundle>> update(
    _is.DatabaseSession session,
    List<ExportBundle> rows, {
    _is.ColumnSelections<ExportBundleTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ExportBundle>(
      rows,
      columns: columns?.call(ExportBundle.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ExportBundle]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ExportBundle> updateRow(
    _is.DatabaseSession session,
    ExportBundle row, {
    _is.ColumnSelections<ExportBundleTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ExportBundle>(
      row,
      columns: columns?.call(ExportBundle.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ExportBundle] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ExportBundle?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ExportBundleUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ExportBundle>(
      id,
      columnValues: columnValues(ExportBundle.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ExportBundle]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ExportBundle>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ExportBundleUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ExportBundleTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ExportBundleTable>? orderBy,
    _is.OrderByListBuilder<ExportBundleTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ExportBundle>(
      columnValues: columnValues(ExportBundle.t.updateTable),
      where: where(ExportBundle.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ExportBundle.t),
      orderByList: orderByList?.call(ExportBundle.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ExportBundle]s in the list and returns the deleted rows.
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
  Future<List<ExportBundle>> delete(
    _is.DatabaseSession session,
    List<ExportBundle> rows, {
    _is.OrderByBuilder<ExportBundleTable>? orderBy,
    _is.OrderByListBuilder<ExportBundleTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ExportBundle>(
      rows,
      orderBy: orderBy?.call(ExportBundle.t),
      orderByList: orderByList?.call(ExportBundle.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ExportBundle].
  Future<ExportBundle> deleteRow(
    _is.DatabaseSession session,
    ExportBundle row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ExportBundle>(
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
  Future<List<ExportBundle>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ExportBundleTable> where,
    _is.OrderByBuilder<ExportBundleTable>? orderBy,
    _is.OrderByListBuilder<ExportBundleTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ExportBundle>(
      where: where(ExportBundle.t),
      orderBy: orderBy?.call(ExportBundle.t),
      orderByList: orderByList?.call(ExportBundle.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ExportBundleTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ExportBundle>(
      where: where?.call(ExportBundle.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ExportBundle] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ExportBundleTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ExportBundle>(
      where: where(ExportBundle.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
