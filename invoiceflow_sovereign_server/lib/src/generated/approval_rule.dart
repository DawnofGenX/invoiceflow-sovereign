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

abstract class ApprovalRule
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ApprovalRule._({
    this.id,
    int? workspaceId,
    required this.name,
    required this.ruleToken,
    required this.minAmountCents,
    this.maxAmountCents,
    required this.approverRole,
    required this.priority,
    bool? active,
  }) : workspaceId = workspaceId ?? 1,
       active = active ?? true;

  factory ApprovalRule({
    int? id,
    int? workspaceId,
    required String name,
    required String ruleToken,
    required int minAmountCents,
    int? maxAmountCents,
    required String approverRole,
    required int priority,
    bool? active,
  }) = _ApprovalRuleImpl;

  factory ApprovalRule.fromJson(Map<String, dynamic> jsonSerialization) {
    return ApprovalRule(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      name: jsonSerialization['name'] as String,
      ruleToken: jsonSerialization['ruleToken'] as String,
      minAmountCents: jsonSerialization['minAmountCents'] as int,
      maxAmountCents: jsonSerialization['maxAmountCents'] as int?,
      approverRole: jsonSerialization['approverRole'] as String,
      priority: jsonSerialization['priority'] as int,
      active: jsonSerialization['active'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['active']),
    );
  }

  static final t = ApprovalRuleTable();

  static const db = ApprovalRuleRepository._();

  @override
  int? id;

  int workspaceId;

  String name;

  String ruleToken;

  int minAmountCents;

  int? maxAmountCents;

  String approverRole;

  int priority;

  bool active;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ApprovalRule]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ApprovalRule copyWith({
    int? id,
    int? workspaceId,
    String? name,
    String? ruleToken,
    int? minAmountCents,
    int? maxAmountCents,
    String? approverRole,
    int? priority,
    bool? active,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ApprovalRule',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'name': name,
      'ruleToken': ruleToken,
      'minAmountCents': minAmountCents,
      if (maxAmountCents != null) 'maxAmountCents': maxAmountCents,
      'approverRole': approverRole,
      'priority': priority,
      'active': active,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ApprovalRule',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'name': name,
      'ruleToken': ruleToken,
      'minAmountCents': minAmountCents,
      if (maxAmountCents != null) 'maxAmountCents': maxAmountCents,
      'approverRole': approverRole,
      'priority': priority,
      'active': active,
    };
  }

  static ApprovalRuleInclude include() {
    return ApprovalRuleInclude._();
  }

  static ApprovalRuleIncludeList includeList({
    _is.WhereExpressionBuilder<ApprovalRuleTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ApprovalRuleTable>? orderBy,
    _is.OrderByListBuilder<ApprovalRuleTable>? orderByList,
    ApprovalRuleInclude? include,
  }) {
    return ApprovalRuleIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ApprovalRule.t),
      orderByList: orderByList?.call(ApprovalRule.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ApprovalRuleImpl extends ApprovalRule {
  _ApprovalRuleImpl({
    int? id,
    int? workspaceId,
    required String name,
    required String ruleToken,
    required int minAmountCents,
    int? maxAmountCents,
    required String approverRole,
    required int priority,
    bool? active,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         name: name,
         ruleToken: ruleToken,
         minAmountCents: minAmountCents,
         maxAmountCents: maxAmountCents,
         approverRole: approverRole,
         priority: priority,
         active: active,
       );

  /// Returns a shallow copy of this [ApprovalRule]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ApprovalRule copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    String? name,
    String? ruleToken,
    int? minAmountCents,
    Object? maxAmountCents = _Undefined,
    String? approverRole,
    int? priority,
    bool? active,
  }) {
    return ApprovalRule(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      name: name ?? this.name,
      ruleToken: ruleToken ?? this.ruleToken,
      minAmountCents: minAmountCents ?? this.minAmountCents,
      maxAmountCents: maxAmountCents is int?
          ? maxAmountCents
          : this.maxAmountCents,
      approverRole: approverRole ?? this.approverRole,
      priority: priority ?? this.priority,
      active: active ?? this.active,
    );
  }
}

class ApprovalRuleUpdateTable extends _is.UpdateTable<ApprovalRuleTable> {
  ApprovalRuleUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<String, String> ruleToken(String value) => _is.ColumnValue(
    table.ruleToken,
    value,
  );

  _is.ColumnValue<int, int> minAmountCents(int value) => _is.ColumnValue(
    table.minAmountCents,
    value,
  );

  _is.ColumnValue<int, int> maxAmountCents(int? value) => _is.ColumnValue(
    table.maxAmountCents,
    value,
  );

  _is.ColumnValue<String, String> approverRole(String value) => _is.ColumnValue(
    table.approverRole,
    value,
  );

  _is.ColumnValue<int, int> priority(int value) => _is.ColumnValue(
    table.priority,
    value,
  );

  _is.ColumnValue<bool, bool> active(bool value) => _is.ColumnValue(
    table.active,
    value,
  );
}

class ApprovalRuleTable extends _is.Table<int?> {
  ApprovalRuleTable({super.tableRelation}) : super(tableName: 'approval_rule') {
    updateTable = ApprovalRuleUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
      hasDefault: true,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    ruleToken = _is.ColumnString(
      'ruleToken',
      this,
    );
    minAmountCents = _is.ColumnInt(
      'minAmountCents',
      this,
    );
    maxAmountCents = _is.ColumnInt(
      'maxAmountCents',
      this,
    );
    approverRole = _is.ColumnString(
      'approverRole',
      this,
    );
    priority = _is.ColumnInt(
      'priority',
      this,
    );
    active = _is.ColumnBool(
      'active',
      this,
      hasDefault: true,
    );
  }

  late final ApprovalRuleUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnString name;

  late final _is.ColumnString ruleToken;

  late final _is.ColumnInt minAmountCents;

  late final _is.ColumnInt maxAmountCents;

  late final _is.ColumnString approverRole;

  late final _is.ColumnInt priority;

  late final _is.ColumnBool active;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    name,
    ruleToken,
    minAmountCents,
    maxAmountCents,
    approverRole,
    priority,
    active,
  ];
}

class ApprovalRuleInclude extends _is.IncludeObject {
  ApprovalRuleInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ApprovalRule.t;
}

class ApprovalRuleIncludeList extends _is.IncludeList {
  ApprovalRuleIncludeList._({
    _is.WhereExpressionBuilder<ApprovalRuleTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ApprovalRule.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ApprovalRule.t;
}

class ApprovalRuleRepository {
  const ApprovalRuleRepository._();

  /// Returns a list of [ApprovalRule]s matching the given query parameters.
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
  Future<List<ApprovalRule>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ApprovalRuleTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ApprovalRuleTable>? orderBy,
    _is.OrderByListBuilder<ApprovalRuleTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ApprovalRule>(
      where: where?.call(ApprovalRule.t),
      orderBy: orderBy?.call(ApprovalRule.t),
      orderByList: orderByList?.call(ApprovalRule.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ApprovalRule]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ApprovalRule.t`.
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
  _ida.Stream<List<ApprovalRule>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ApprovalRuleTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ApprovalRuleTable>? orderBy,
    _is.OrderByListBuilder<ApprovalRuleTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ApprovalRule>(
      where: where?.call(ApprovalRule.t),
      orderBy: orderBy?.call(ApprovalRule.t),
      orderByList: orderByList?.call(ApprovalRule.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ApprovalRule] matching the given query parameters.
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
  Future<ApprovalRule?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ApprovalRuleTable>? where,
    int? offset,
    _is.OrderByBuilder<ApprovalRuleTable>? orderBy,
    _is.OrderByListBuilder<ApprovalRuleTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ApprovalRule>(
      where: where?.call(ApprovalRule.t),
      orderBy: orderBy?.call(ApprovalRule.t),
      orderByList: orderByList?.call(ApprovalRule.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ApprovalRule] by its [id] or null if no such row exists.
  Future<ApprovalRule?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ApprovalRule>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ApprovalRule]s in the list and returns the inserted rows.
  ///
  /// The returned [ApprovalRule]s will have their `id` fields set.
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
  Future<List<ApprovalRule>> insert(
    _is.DatabaseSession session,
    List<ApprovalRule> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ApprovalRule>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ApprovalRule] and returns the inserted row.
  ///
  /// The returned [ApprovalRule] will have its `id` field set.
  Future<ApprovalRule> insertRow(
    _is.DatabaseSession session,
    ApprovalRule row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ApprovalRule>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ApprovalRule]s in the list and returns the resulting rows.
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
  /// The returned [ApprovalRule]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ApprovalRule>> upsert(
    _is.DatabaseSession session,
    List<ApprovalRule> rows, {
    required _is.ColumnSelections<ApprovalRuleTable> conflictColumns,
    _is.ColumnSelections<ApprovalRuleTable>? updateColumns,
    _is.WhereExpressionBuilder<ApprovalRuleTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ApprovalRule>(
      rows,
      conflictColumns: conflictColumns(ApprovalRule.t),
      updateColumns: updateColumns?.call(ApprovalRule.t),
      updateWhere: updateWhere?.call(ApprovalRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ApprovalRule] and returns the resulting row.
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
  /// The returned [ApprovalRule] will have its `id` field set.
  Future<ApprovalRule?> upsertRow(
    _is.DatabaseSession session,
    ApprovalRule row, {
    required _is.ColumnSelections<ApprovalRuleTable> conflictColumns,
    _is.ColumnSelections<ApprovalRuleTable>? updateColumns,
    _is.WhereExpressionBuilder<ApprovalRuleTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ApprovalRule>(
      row,
      conflictColumns: conflictColumns(ApprovalRule.t),
      updateColumns: updateColumns?.call(ApprovalRule.t),
      updateWhere: updateWhere?.call(ApprovalRule.t),
      transaction: transaction,
    );
  }

  /// Updates all [ApprovalRule]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ApprovalRule>> update(
    _is.DatabaseSession session,
    List<ApprovalRule> rows, {
    _is.ColumnSelections<ApprovalRuleTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ApprovalRule>(
      rows,
      columns: columns?.call(ApprovalRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ApprovalRule]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ApprovalRule> updateRow(
    _is.DatabaseSession session,
    ApprovalRule row, {
    _is.ColumnSelections<ApprovalRuleTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ApprovalRule>(
      row,
      columns: columns?.call(ApprovalRule.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ApprovalRule] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ApprovalRule?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ApprovalRuleUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ApprovalRule>(
      id,
      columnValues: columnValues(ApprovalRule.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ApprovalRule]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ApprovalRule>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ApprovalRuleUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ApprovalRuleTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ApprovalRuleTable>? orderBy,
    _is.OrderByListBuilder<ApprovalRuleTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ApprovalRule>(
      columnValues: columnValues(ApprovalRule.t.updateTable),
      where: where(ApprovalRule.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ApprovalRule.t),
      orderByList: orderByList?.call(ApprovalRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ApprovalRule]s in the list and returns the deleted rows.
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
  Future<List<ApprovalRule>> delete(
    _is.DatabaseSession session,
    List<ApprovalRule> rows, {
    _is.OrderByBuilder<ApprovalRuleTable>? orderBy,
    _is.OrderByListBuilder<ApprovalRuleTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ApprovalRule>(
      rows,
      orderBy: orderBy?.call(ApprovalRule.t),
      orderByList: orderByList?.call(ApprovalRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ApprovalRule].
  Future<ApprovalRule> deleteRow(
    _is.DatabaseSession session,
    ApprovalRule row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ApprovalRule>(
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
  Future<List<ApprovalRule>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ApprovalRuleTable> where,
    _is.OrderByBuilder<ApprovalRuleTable>? orderBy,
    _is.OrderByListBuilder<ApprovalRuleTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ApprovalRule>(
      where: where(ApprovalRule.t),
      orderBy: orderBy?.call(ApprovalRule.t),
      orderByList: orderByList?.call(ApprovalRule.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ApprovalRuleTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ApprovalRule>(
      where: where?.call(ApprovalRule.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ApprovalRule] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ApprovalRuleTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ApprovalRule>(
      where: where(ApprovalRule.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
