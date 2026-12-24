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

abstract class KeyRegistry
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  KeyRegistry._({
    this.id,
    int? workspaceId,
    required this.purpose,
    required this.algIds,
    required this.publicKeyBase64,
    required this.keyFingerprint,
    this.privateKeyBase64,
    DateTime? createdAt,
  }) : workspaceId = workspaceId ?? 1,
       createdAt = createdAt ?? DateTime.now();

  factory KeyRegistry({
    int? id,
    int? workspaceId,
    required String purpose,
    required String algIds,
    required String publicKeyBase64,
    required String keyFingerprint,
    String? privateKeyBase64,
    DateTime? createdAt,
  }) = _KeyRegistryImpl;

  factory KeyRegistry.fromJson(Map<String, dynamic> jsonSerialization) {
    return KeyRegistry(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      purpose: jsonSerialization['purpose'] as String,
      algIds: jsonSerialization['algIds'] as String,
      publicKeyBase64: jsonSerialization['publicKeyBase64'] as String,
      keyFingerprint: jsonSerialization['keyFingerprint'] as String,
      privateKeyBase64: jsonSerialization['privateKeyBase64'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = KeyRegistryTable();

  static const db = KeyRegistryRepository._();

  @override
  int? id;

  int workspaceId;

  String purpose;

  String algIds;

  String publicKeyBase64;

  String keyFingerprint;

  String? privateKeyBase64;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [KeyRegistry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  KeyRegistry copyWith({
    int? id,
    int? workspaceId,
    String? purpose,
    String? algIds,
    String? publicKeyBase64,
    String? keyFingerprint,
    String? privateKeyBase64,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'KeyRegistry',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'purpose': purpose,
      'algIds': algIds,
      'publicKeyBase64': publicKeyBase64,
      'keyFingerprint': keyFingerprint,
      if (privateKeyBase64 != null) 'privateKeyBase64': privateKeyBase64,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'KeyRegistry',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'purpose': purpose,
      'algIds': algIds,
      'publicKeyBase64': publicKeyBase64,
      'keyFingerprint': keyFingerprint,
      'createdAt': createdAt.toJson(),
    };
  }

  static KeyRegistryInclude include() {
    return KeyRegistryInclude._();
  }

  static KeyRegistryIncludeList includeList({
    _is.WhereExpressionBuilder<KeyRegistryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<KeyRegistryTable>? orderBy,
    _is.OrderByListBuilder<KeyRegistryTable>? orderByList,
    KeyRegistryInclude? include,
  }) {
    return KeyRegistryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(KeyRegistry.t),
      orderByList: orderByList?.call(KeyRegistry.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _KeyRegistryImpl extends KeyRegistry {
  _KeyRegistryImpl({
    int? id,
    int? workspaceId,
    required String purpose,
    required String algIds,
    required String publicKeyBase64,
    required String keyFingerprint,
    String? privateKeyBase64,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         purpose: purpose,
         algIds: algIds,
         publicKeyBase64: publicKeyBase64,
         keyFingerprint: keyFingerprint,
         privateKeyBase64: privateKeyBase64,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [KeyRegistry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  KeyRegistry copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    String? purpose,
    String? algIds,
    String? publicKeyBase64,
    String? keyFingerprint,
    Object? privateKeyBase64 = _Undefined,
    DateTime? createdAt,
  }) {
    return KeyRegistry(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      purpose: purpose ?? this.purpose,
      algIds: algIds ?? this.algIds,
      publicKeyBase64: publicKeyBase64 ?? this.publicKeyBase64,
      keyFingerprint: keyFingerprint ?? this.keyFingerprint,
      privateKeyBase64: privateKeyBase64 is String?
          ? privateKeyBase64
          : this.privateKeyBase64,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class KeyRegistryUpdateTable extends _is.UpdateTable<KeyRegistryTable> {
  KeyRegistryUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<String, String> purpose(String value) => _is.ColumnValue(
    table.purpose,
    value,
  );

  _is.ColumnValue<String, String> algIds(String value) => _is.ColumnValue(
    table.algIds,
    value,
  );

  _is.ColumnValue<String, String> publicKeyBase64(String value) =>
      _is.ColumnValue(
        table.publicKeyBase64,
        value,
      );

  _is.ColumnValue<String, String> keyFingerprint(String value) =>
      _is.ColumnValue(
        table.keyFingerprint,
        value,
      );

  _is.ColumnValue<String, String> privateKeyBase64(String? value) =>
      _is.ColumnValue(
        table.privateKeyBase64,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class KeyRegistryTable extends _is.Table<int?> {
  KeyRegistryTable({super.tableRelation}) : super(tableName: 'key_registry') {
    updateTable = KeyRegistryUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
      hasDefault: true,
    );
    purpose = _is.ColumnString(
      'purpose',
      this,
    );
    algIds = _is.ColumnString(
      'algIds',
      this,
    );
    publicKeyBase64 = _is.ColumnString(
      'publicKeyBase64',
      this,
    );
    keyFingerprint = _is.ColumnString(
      'keyFingerprint',
      this,
    );
    privateKeyBase64 = _is.ColumnString(
      'privateKeyBase64',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final KeyRegistryUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnString purpose;

  late final _is.ColumnString algIds;

  late final _is.ColumnString publicKeyBase64;

  late final _is.ColumnString keyFingerprint;

  late final _is.ColumnString privateKeyBase64;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    purpose,
    algIds,
    publicKeyBase64,
    keyFingerprint,
    privateKeyBase64,
    createdAt,
  ];
}

class KeyRegistryInclude extends _is.IncludeObject {
  KeyRegistryInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => KeyRegistry.t;
}

class KeyRegistryIncludeList extends _is.IncludeList {
  KeyRegistryIncludeList._({
    _is.WhereExpressionBuilder<KeyRegistryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(KeyRegistry.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => KeyRegistry.t;
}

class KeyRegistryRepository {
  const KeyRegistryRepository._();

  /// Returns a list of [KeyRegistry]s matching the given query parameters.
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
  Future<List<KeyRegistry>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<KeyRegistryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<KeyRegistryTable>? orderBy,
    _is.OrderByListBuilder<KeyRegistryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<KeyRegistry>(
      where: where?.call(KeyRegistry.t),
      orderBy: orderBy?.call(KeyRegistry.t),
      orderByList: orderByList?.call(KeyRegistry.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [KeyRegistry]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `KeyRegistry.t`.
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
  _ida.Stream<List<KeyRegistry>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<KeyRegistryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<KeyRegistryTable>? orderBy,
    _is.OrderByListBuilder<KeyRegistryTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<KeyRegistry>(
      where: where?.call(KeyRegistry.t),
      orderBy: orderBy?.call(KeyRegistry.t),
      orderByList: orderByList?.call(KeyRegistry.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [KeyRegistry] matching the given query parameters.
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
  Future<KeyRegistry?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<KeyRegistryTable>? where,
    int? offset,
    _is.OrderByBuilder<KeyRegistryTable>? orderBy,
    _is.OrderByListBuilder<KeyRegistryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<KeyRegistry>(
      where: where?.call(KeyRegistry.t),
      orderBy: orderBy?.call(KeyRegistry.t),
      orderByList: orderByList?.call(KeyRegistry.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [KeyRegistry] by its [id] or null if no such row exists.
  Future<KeyRegistry?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<KeyRegistry>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [KeyRegistry]s in the list and returns the inserted rows.
  ///
  /// The returned [KeyRegistry]s will have their `id` fields set.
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
  Future<List<KeyRegistry>> insert(
    _is.DatabaseSession session,
    List<KeyRegistry> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<KeyRegistry>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [KeyRegistry] and returns the inserted row.
  ///
  /// The returned [KeyRegistry] will have its `id` field set.
  Future<KeyRegistry> insertRow(
    _is.DatabaseSession session,
    KeyRegistry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<KeyRegistry>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [KeyRegistry]s in the list and returns the resulting rows.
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
  /// The returned [KeyRegistry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<KeyRegistry>> upsert(
    _is.DatabaseSession session,
    List<KeyRegistry> rows, {
    required _is.ColumnSelections<KeyRegistryTable> conflictColumns,
    _is.ColumnSelections<KeyRegistryTable>? updateColumns,
    _is.WhereExpressionBuilder<KeyRegistryTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<KeyRegistry>(
      rows,
      conflictColumns: conflictColumns(KeyRegistry.t),
      updateColumns: updateColumns?.call(KeyRegistry.t),
      updateWhere: updateWhere?.call(KeyRegistry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [KeyRegistry] and returns the resulting row.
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
  /// The returned [KeyRegistry] will have its `id` field set.
  Future<KeyRegistry?> upsertRow(
    _is.DatabaseSession session,
    KeyRegistry row, {
    required _is.ColumnSelections<KeyRegistryTable> conflictColumns,
    _is.ColumnSelections<KeyRegistryTable>? updateColumns,
    _is.WhereExpressionBuilder<KeyRegistryTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<KeyRegistry>(
      row,
      conflictColumns: conflictColumns(KeyRegistry.t),
      updateColumns: updateColumns?.call(KeyRegistry.t),
      updateWhere: updateWhere?.call(KeyRegistry.t),
      transaction: transaction,
    );
  }

  /// Updates all [KeyRegistry]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<KeyRegistry>> update(
    _is.DatabaseSession session,
    List<KeyRegistry> rows, {
    _is.ColumnSelections<KeyRegistryTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<KeyRegistry>(
      rows,
      columns: columns?.call(KeyRegistry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [KeyRegistry]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<KeyRegistry> updateRow(
    _is.DatabaseSession session,
    KeyRegistry row, {
    _is.ColumnSelections<KeyRegistryTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<KeyRegistry>(
      row,
      columns: columns?.call(KeyRegistry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [KeyRegistry] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<KeyRegistry?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<KeyRegistryUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<KeyRegistry>(
      id,
      columnValues: columnValues(KeyRegistry.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [KeyRegistry]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<KeyRegistry>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<KeyRegistryUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<KeyRegistryTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<KeyRegistryTable>? orderBy,
    _is.OrderByListBuilder<KeyRegistryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<KeyRegistry>(
      columnValues: columnValues(KeyRegistry.t.updateTable),
      where: where(KeyRegistry.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(KeyRegistry.t),
      orderByList: orderByList?.call(KeyRegistry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [KeyRegistry]s in the list and returns the deleted rows.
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
  Future<List<KeyRegistry>> delete(
    _is.DatabaseSession session,
    List<KeyRegistry> rows, {
    _is.OrderByBuilder<KeyRegistryTable>? orderBy,
    _is.OrderByListBuilder<KeyRegistryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<KeyRegistry>(
      rows,
      orderBy: orderBy?.call(KeyRegistry.t),
      orderByList: orderByList?.call(KeyRegistry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [KeyRegistry].
  Future<KeyRegistry> deleteRow(
    _is.DatabaseSession session,
    KeyRegistry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<KeyRegistry>(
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
  Future<List<KeyRegistry>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<KeyRegistryTable> where,
    _is.OrderByBuilder<KeyRegistryTable>? orderBy,
    _is.OrderByListBuilder<KeyRegistryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<KeyRegistry>(
      where: where(KeyRegistry.t),
      orderBy: orderBy?.call(KeyRegistry.t),
      orderByList: orderByList?.call(KeyRegistry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<KeyRegistryTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<KeyRegistry>(
      where: where?.call(KeyRegistry.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [KeyRegistry] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<KeyRegistryTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<KeyRegistry>(
      where: where(KeyRegistry.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
