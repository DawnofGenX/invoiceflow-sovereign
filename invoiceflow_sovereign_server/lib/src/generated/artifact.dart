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

abstract class Artifact
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Artifact._({
    this.id,
    int? workspaceId,
    this.invoiceId,
    this.exportId,
    required this.kind,
    this.fileName,
    String? aeadAlg,
    required this.nonceBase64,
    required this.ciphertextBase64,
    required this.wrappedDekJson,
    DateTime? createdAt,
  }) : workspaceId = workspaceId ?? 1,
       aeadAlg = aeadAlg ?? 'AES-256-GCM',
       createdAt = createdAt ?? DateTime.now();

  factory Artifact({
    int? id,
    int? workspaceId,
    int? invoiceId,
    int? exportId,
    required String kind,
    String? fileName,
    String? aeadAlg,
    required String nonceBase64,
    required String ciphertextBase64,
    required String wrappedDekJson,
    DateTime? createdAt,
  }) = _ArtifactImpl;

  factory Artifact.fromJson(Map<String, dynamic> jsonSerialization) {
    return Artifact(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      invoiceId: jsonSerialization['invoiceId'] as int?,
      exportId: jsonSerialization['exportId'] as int?,
      kind: jsonSerialization['kind'] as String,
      fileName: jsonSerialization['fileName'] as String?,
      aeadAlg: jsonSerialization['aeadAlg'] as String?,
      nonceBase64: jsonSerialization['nonceBase64'] as String,
      ciphertextBase64: jsonSerialization['ciphertextBase64'] as String,
      wrappedDekJson: jsonSerialization['wrappedDekJson'] as String,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = ArtifactTable();

  static const db = ArtifactRepository._();

  @override
  int? id;

  int workspaceId;

  int? invoiceId;

  int? exportId;

  String kind;

  String? fileName;

  String aeadAlg;

  String nonceBase64;

  String ciphertextBase64;

  String wrappedDekJson;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Artifact]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Artifact copyWith({
    int? id,
    int? workspaceId,
    int? invoiceId,
    int? exportId,
    String? kind,
    String? fileName,
    String? aeadAlg,
    String? nonceBase64,
    String? ciphertextBase64,
    String? wrappedDekJson,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Artifact',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      if (invoiceId != null) 'invoiceId': invoiceId,
      if (exportId != null) 'exportId': exportId,
      'kind': kind,
      if (fileName != null) 'fileName': fileName,
      'aeadAlg': aeadAlg,
      'nonceBase64': nonceBase64,
      'ciphertextBase64': ciphertextBase64,
      'wrappedDekJson': wrappedDekJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Artifact',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      if (invoiceId != null) 'invoiceId': invoiceId,
      if (exportId != null) 'exportId': exportId,
      'kind': kind,
      if (fileName != null) 'fileName': fileName,
      'aeadAlg': aeadAlg,
      'nonceBase64': nonceBase64,
      'ciphertextBase64': ciphertextBase64,
      'wrappedDekJson': wrappedDekJson,
      'createdAt': createdAt.toJson(),
    };
  }

  static ArtifactInclude include() {
    return ArtifactInclude._();
  }

  static ArtifactIncludeList includeList({
    _is.WhereExpressionBuilder<ArtifactTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ArtifactTable>? orderBy,
    _is.OrderByListBuilder<ArtifactTable>? orderByList,
    ArtifactInclude? include,
  }) {
    return ArtifactIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Artifact.t),
      orderByList: orderByList?.call(Artifact.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ArtifactImpl extends Artifact {
  _ArtifactImpl({
    int? id,
    int? workspaceId,
    int? invoiceId,
    int? exportId,
    required String kind,
    String? fileName,
    String? aeadAlg,
    required String nonceBase64,
    required String ciphertextBase64,
    required String wrappedDekJson,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         invoiceId: invoiceId,
         exportId: exportId,
         kind: kind,
         fileName: fileName,
         aeadAlg: aeadAlg,
         nonceBase64: nonceBase64,
         ciphertextBase64: ciphertextBase64,
         wrappedDekJson: wrappedDekJson,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Artifact]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Artifact copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    Object? invoiceId = _Undefined,
    Object? exportId = _Undefined,
    String? kind,
    Object? fileName = _Undefined,
    String? aeadAlg,
    String? nonceBase64,
    String? ciphertextBase64,
    String? wrappedDekJson,
    DateTime? createdAt,
  }) {
    return Artifact(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      invoiceId: invoiceId is int? ? invoiceId : this.invoiceId,
      exportId: exportId is int? ? exportId : this.exportId,
      kind: kind ?? this.kind,
      fileName: fileName is String? ? fileName : this.fileName,
      aeadAlg: aeadAlg ?? this.aeadAlg,
      nonceBase64: nonceBase64 ?? this.nonceBase64,
      ciphertextBase64: ciphertextBase64 ?? this.ciphertextBase64,
      wrappedDekJson: wrappedDekJson ?? this.wrappedDekJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class ArtifactUpdateTable extends _is.UpdateTable<ArtifactTable> {
  ArtifactUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<int, int> invoiceId(int? value) => _is.ColumnValue(
    table.invoiceId,
    value,
  );

  _is.ColumnValue<int, int> exportId(int? value) => _is.ColumnValue(
    table.exportId,
    value,
  );

  _is.ColumnValue<String, String> kind(String value) => _is.ColumnValue(
    table.kind,
    value,
  );

  _is.ColumnValue<String, String> fileName(String? value) => _is.ColumnValue(
    table.fileName,
    value,
  );

  _is.ColumnValue<String, String> aeadAlg(String value) => _is.ColumnValue(
    table.aeadAlg,
    value,
  );

  _is.ColumnValue<String, String> nonceBase64(String value) => _is.ColumnValue(
    table.nonceBase64,
    value,
  );

  _is.ColumnValue<String, String> ciphertextBase64(String value) =>
      _is.ColumnValue(
        table.ciphertextBase64,
        value,
      );

  _is.ColumnValue<String, String> wrappedDekJson(String value) =>
      _is.ColumnValue(
        table.wrappedDekJson,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class ArtifactTable extends _is.Table<int?> {
  ArtifactTable({super.tableRelation}) : super(tableName: 'artifact') {
    updateTable = ArtifactUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
      hasDefault: true,
    );
    invoiceId = _is.ColumnInt(
      'invoiceId',
      this,
    );
    exportId = _is.ColumnInt(
      'exportId',
      this,
    );
    kind = _is.ColumnString(
      'kind',
      this,
    );
    fileName = _is.ColumnString(
      'fileName',
      this,
    );
    aeadAlg = _is.ColumnString(
      'aeadAlg',
      this,
      hasDefault: true,
    );
    nonceBase64 = _is.ColumnString(
      'nonceBase64',
      this,
    );
    ciphertextBase64 = _is.ColumnString(
      'ciphertextBase64',
      this,
    );
    wrappedDekJson = _is.ColumnString(
      'wrappedDekJson',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final ArtifactUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnInt invoiceId;

  late final _is.ColumnInt exportId;

  late final _is.ColumnString kind;

  late final _is.ColumnString fileName;

  late final _is.ColumnString aeadAlg;

  late final _is.ColumnString nonceBase64;

  late final _is.ColumnString ciphertextBase64;

  late final _is.ColumnString wrappedDekJson;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    invoiceId,
    exportId,
    kind,
    fileName,
    aeadAlg,
    nonceBase64,
    ciphertextBase64,
    wrappedDekJson,
    createdAt,
  ];
}

class ArtifactInclude extends _is.IncludeObject {
  ArtifactInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Artifact.t;
}

class ArtifactIncludeList extends _is.IncludeList {
  ArtifactIncludeList._({
    _is.WhereExpressionBuilder<ArtifactTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Artifact.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Artifact.t;
}

class ArtifactRepository {
  const ArtifactRepository._();

  /// Returns a list of [Artifact]s matching the given query parameters.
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
  Future<List<Artifact>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ArtifactTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ArtifactTable>? orderBy,
    _is.OrderByListBuilder<ArtifactTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Artifact>(
      where: where?.call(Artifact.t),
      orderBy: orderBy?.call(Artifact.t),
      orderByList: orderByList?.call(Artifact.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Artifact]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Artifact.t`.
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
  _ida.Stream<List<Artifact>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ArtifactTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ArtifactTable>? orderBy,
    _is.OrderByListBuilder<ArtifactTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Artifact>(
      where: where?.call(Artifact.t),
      orderBy: orderBy?.call(Artifact.t),
      orderByList: orderByList?.call(Artifact.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Artifact] matching the given query parameters.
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
  Future<Artifact?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ArtifactTable>? where,
    int? offset,
    _is.OrderByBuilder<ArtifactTable>? orderBy,
    _is.OrderByListBuilder<ArtifactTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Artifact>(
      where: where?.call(Artifact.t),
      orderBy: orderBy?.call(Artifact.t),
      orderByList: orderByList?.call(Artifact.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Artifact] by its [id] or null if no such row exists.
  Future<Artifact?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Artifact>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Artifact]s in the list and returns the inserted rows.
  ///
  /// The returned [Artifact]s will have their `id` fields set.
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
  Future<List<Artifact>> insert(
    _is.DatabaseSession session,
    List<Artifact> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Artifact>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Artifact] and returns the inserted row.
  ///
  /// The returned [Artifact] will have its `id` field set.
  Future<Artifact> insertRow(
    _is.DatabaseSession session,
    Artifact row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Artifact>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Artifact]s in the list and returns the resulting rows.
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
  /// The returned [Artifact]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Artifact>> upsert(
    _is.DatabaseSession session,
    List<Artifact> rows, {
    required _is.ColumnSelections<ArtifactTable> conflictColumns,
    _is.ColumnSelections<ArtifactTable>? updateColumns,
    _is.WhereExpressionBuilder<ArtifactTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Artifact>(
      rows,
      conflictColumns: conflictColumns(Artifact.t),
      updateColumns: updateColumns?.call(Artifact.t),
      updateWhere: updateWhere?.call(Artifact.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Artifact] and returns the resulting row.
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
  /// The returned [Artifact] will have its `id` field set.
  Future<Artifact?> upsertRow(
    _is.DatabaseSession session,
    Artifact row, {
    required _is.ColumnSelections<ArtifactTable> conflictColumns,
    _is.ColumnSelections<ArtifactTable>? updateColumns,
    _is.WhereExpressionBuilder<ArtifactTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Artifact>(
      row,
      conflictColumns: conflictColumns(Artifact.t),
      updateColumns: updateColumns?.call(Artifact.t),
      updateWhere: updateWhere?.call(Artifact.t),
      transaction: transaction,
    );
  }

  /// Updates all [Artifact]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Artifact>> update(
    _is.DatabaseSession session,
    List<Artifact> rows, {
    _is.ColumnSelections<ArtifactTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Artifact>(
      rows,
      columns: columns?.call(Artifact.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Artifact]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Artifact> updateRow(
    _is.DatabaseSession session,
    Artifact row, {
    _is.ColumnSelections<ArtifactTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Artifact>(
      row,
      columns: columns?.call(Artifact.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Artifact] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Artifact?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ArtifactUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Artifact>(
      id,
      columnValues: columnValues(Artifact.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Artifact]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Artifact>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ArtifactUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ArtifactTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ArtifactTable>? orderBy,
    _is.OrderByListBuilder<ArtifactTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Artifact>(
      columnValues: columnValues(Artifact.t.updateTable),
      where: where(Artifact.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Artifact.t),
      orderByList: orderByList?.call(Artifact.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Artifact]s in the list and returns the deleted rows.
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
  Future<List<Artifact>> delete(
    _is.DatabaseSession session,
    List<Artifact> rows, {
    _is.OrderByBuilder<ArtifactTable>? orderBy,
    _is.OrderByListBuilder<ArtifactTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Artifact>(
      rows,
      orderBy: orderBy?.call(Artifact.t),
      orderByList: orderByList?.call(Artifact.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Artifact].
  Future<Artifact> deleteRow(
    _is.DatabaseSession session,
    Artifact row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Artifact>(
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
  Future<List<Artifact>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ArtifactTable> where,
    _is.OrderByBuilder<ArtifactTable>? orderBy,
    _is.OrderByListBuilder<ArtifactTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Artifact>(
      where: where(Artifact.t),
      orderBy: orderBy?.call(Artifact.t),
      orderByList: orderByList?.call(Artifact.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ArtifactTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Artifact>(
      where: where?.call(Artifact.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Artifact] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ArtifactTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Artifact>(
      where: where(Artifact.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
