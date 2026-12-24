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

abstract class AuditEntry
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  AuditEntry._({
    this.id,
    int? workspaceId,
    required this.seq,
    this.invoiceId,
    required this.actor,
    this.actorRole,
    required this.action,
    required this.reasoning,
    required this.confidence,
    this.ruleFired,
    this.inputSnapshot,
    this.outputSnapshot,
    int? durationMs,
    required this.prevHash,
    required this.entryHash,
    this.signatureJson,
    DateTime? createdAt,
  }) : workspaceId = workspaceId ?? 1,
       durationMs = durationMs ?? 0,
       createdAt = createdAt ?? DateTime.now();

  factory AuditEntry({
    int? id,
    int? workspaceId,
    required int seq,
    int? invoiceId,
    required String actor,
    String? actorRole,
    required String action,
    required String reasoning,
    required double confidence,
    String? ruleFired,
    String? inputSnapshot,
    String? outputSnapshot,
    int? durationMs,
    required String prevHash,
    required String entryHash,
    String? signatureJson,
    DateTime? createdAt,
  }) = _AuditEntryImpl;

  factory AuditEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return AuditEntry(
      id: jsonSerialization['id'] as int?,
      workspaceId: jsonSerialization['workspaceId'] as int?,
      seq: jsonSerialization['seq'] as int,
      invoiceId: jsonSerialization['invoiceId'] as int?,
      actor: jsonSerialization['actor'] as String,
      actorRole: jsonSerialization['actorRole'] as String?,
      action: jsonSerialization['action'] as String,
      reasoning: jsonSerialization['reasoning'] as String,
      confidence: (jsonSerialization['confidence'] as num).toDouble(),
      ruleFired: jsonSerialization['ruleFired'] as String?,
      inputSnapshot: jsonSerialization['inputSnapshot'] as String?,
      outputSnapshot: jsonSerialization['outputSnapshot'] as String?,
      durationMs: jsonSerialization['durationMs'] as int?,
      prevHash: jsonSerialization['prevHash'] as String,
      entryHash: jsonSerialization['entryHash'] as String,
      signatureJson: jsonSerialization['signatureJson'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = AuditEntryTable();

  static const db = AuditEntryRepository._();

  @override
  int? id;

  int workspaceId;

  int seq;

  int? invoiceId;

  String actor;

  String? actorRole;

  String action;

  String reasoning;

  double confidence;

  String? ruleFired;

  String? inputSnapshot;

  String? outputSnapshot;

  int durationMs;

  String prevHash;

  String entryHash;

  String? signatureJson;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [AuditEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AuditEntry copyWith({
    int? id,
    int? workspaceId,
    int? seq,
    int? invoiceId,
    String? actor,
    String? actorRole,
    String? action,
    String? reasoning,
    double? confidence,
    String? ruleFired,
    String? inputSnapshot,
    String? outputSnapshot,
    int? durationMs,
    String? prevHash,
    String? entryHash,
    String? signatureJson,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AuditEntry',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'seq': seq,
      if (invoiceId != null) 'invoiceId': invoiceId,
      'actor': actor,
      if (actorRole != null) 'actorRole': actorRole,
      'action': action,
      'reasoning': reasoning,
      'confidence': confidence,
      if (ruleFired != null) 'ruleFired': ruleFired,
      if (inputSnapshot != null) 'inputSnapshot': inputSnapshot,
      if (outputSnapshot != null) 'outputSnapshot': outputSnapshot,
      'durationMs': durationMs,
      'prevHash': prevHash,
      'entryHash': entryHash,
      if (signatureJson != null) 'signatureJson': signatureJson,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AuditEntry',
      if (id != null) 'id': id,
      'workspaceId': workspaceId,
      'seq': seq,
      if (invoiceId != null) 'invoiceId': invoiceId,
      'actor': actor,
      if (actorRole != null) 'actorRole': actorRole,
      'action': action,
      'reasoning': reasoning,
      'confidence': confidence,
      if (ruleFired != null) 'ruleFired': ruleFired,
      if (inputSnapshot != null) 'inputSnapshot': inputSnapshot,
      if (outputSnapshot != null) 'outputSnapshot': outputSnapshot,
      'durationMs': durationMs,
      'prevHash': prevHash,
      'entryHash': entryHash,
      if (signatureJson != null) 'signatureJson': signatureJson,
      'createdAt': createdAt.toJson(),
    };
  }

  static AuditEntryInclude include() {
    return AuditEntryInclude._();
  }

  static AuditEntryIncludeList includeList({
    _is.WhereExpressionBuilder<AuditEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AuditEntryTable>? orderBy,
    _is.OrderByListBuilder<AuditEntryTable>? orderByList,
    AuditEntryInclude? include,
  }) {
    return AuditEntryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AuditEntry.t),
      orderByList: orderByList?.call(AuditEntry.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AuditEntryImpl extends AuditEntry {
  _AuditEntryImpl({
    int? id,
    int? workspaceId,
    required int seq,
    int? invoiceId,
    required String actor,
    String? actorRole,
    required String action,
    required String reasoning,
    required double confidence,
    String? ruleFired,
    String? inputSnapshot,
    String? outputSnapshot,
    int? durationMs,
    required String prevHash,
    required String entryHash,
    String? signatureJson,
    DateTime? createdAt,
  }) : super._(
         id: id,
         workspaceId: workspaceId,
         seq: seq,
         invoiceId: invoiceId,
         actor: actor,
         actorRole: actorRole,
         action: action,
         reasoning: reasoning,
         confidence: confidence,
         ruleFired: ruleFired,
         inputSnapshot: inputSnapshot,
         outputSnapshot: outputSnapshot,
         durationMs: durationMs,
         prevHash: prevHash,
         entryHash: entryHash,
         signatureJson: signatureJson,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AuditEntry]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  AuditEntry copyWith({
    Object? id = _Undefined,
    int? workspaceId,
    int? seq,
    Object? invoiceId = _Undefined,
    String? actor,
    Object? actorRole = _Undefined,
    String? action,
    String? reasoning,
    double? confidence,
    Object? ruleFired = _Undefined,
    Object? inputSnapshot = _Undefined,
    Object? outputSnapshot = _Undefined,
    int? durationMs,
    String? prevHash,
    String? entryHash,
    Object? signatureJson = _Undefined,
    DateTime? createdAt,
  }) {
    return AuditEntry(
      id: id is int? ? id : this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      seq: seq ?? this.seq,
      invoiceId: invoiceId is int? ? invoiceId : this.invoiceId,
      actor: actor ?? this.actor,
      actorRole: actorRole is String? ? actorRole : this.actorRole,
      action: action ?? this.action,
      reasoning: reasoning ?? this.reasoning,
      confidence: confidence ?? this.confidence,
      ruleFired: ruleFired is String? ? ruleFired : this.ruleFired,
      inputSnapshot: inputSnapshot is String?
          ? inputSnapshot
          : this.inputSnapshot,
      outputSnapshot: outputSnapshot is String?
          ? outputSnapshot
          : this.outputSnapshot,
      durationMs: durationMs ?? this.durationMs,
      prevHash: prevHash ?? this.prevHash,
      entryHash: entryHash ?? this.entryHash,
      signatureJson: signatureJson is String?
          ? signatureJson
          : this.signatureJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class AuditEntryUpdateTable extends _is.UpdateTable<AuditEntryTable> {
  AuditEntryUpdateTable(super.table);

  _is.ColumnValue<int, int> workspaceId(int value) => _is.ColumnValue(
    table.workspaceId,
    value,
  );

  _is.ColumnValue<int, int> seq(int value) => _is.ColumnValue(
    table.seq,
    value,
  );

  _is.ColumnValue<int, int> invoiceId(int? value) => _is.ColumnValue(
    table.invoiceId,
    value,
  );

  _is.ColumnValue<String, String> actor(String value) => _is.ColumnValue(
    table.actor,
    value,
  );

  _is.ColumnValue<String, String> actorRole(String? value) => _is.ColumnValue(
    table.actorRole,
    value,
  );

  _is.ColumnValue<String, String> action(String value) => _is.ColumnValue(
    table.action,
    value,
  );

  _is.ColumnValue<String, String> reasoning(String value) => _is.ColumnValue(
    table.reasoning,
    value,
  );

  _is.ColumnValue<double, double> confidence(double value) => _is.ColumnValue(
    table.confidence,
    value,
  );

  _is.ColumnValue<String, String> ruleFired(String? value) => _is.ColumnValue(
    table.ruleFired,
    value,
  );

  _is.ColumnValue<String, String> inputSnapshot(String? value) =>
      _is.ColumnValue(
        table.inputSnapshot,
        value,
      );

  _is.ColumnValue<String, String> outputSnapshot(String? value) =>
      _is.ColumnValue(
        table.outputSnapshot,
        value,
      );

  _is.ColumnValue<int, int> durationMs(int value) => _is.ColumnValue(
    table.durationMs,
    value,
  );

  _is.ColumnValue<String, String> prevHash(String value) => _is.ColumnValue(
    table.prevHash,
    value,
  );

  _is.ColumnValue<String, String> entryHash(String value) => _is.ColumnValue(
    table.entryHash,
    value,
  );

  _is.ColumnValue<String, String> signatureJson(String? value) =>
      _is.ColumnValue(
        table.signatureJson,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class AuditEntryTable extends _is.Table<int?> {
  AuditEntryTable({super.tableRelation}) : super(tableName: 'audit_entry') {
    updateTable = AuditEntryUpdateTable(this);
    workspaceId = _is.ColumnInt(
      'workspaceId',
      this,
      hasDefault: true,
    );
    seq = _is.ColumnInt(
      'seq',
      this,
    );
    invoiceId = _is.ColumnInt(
      'invoiceId',
      this,
    );
    actor = _is.ColumnString(
      'actor',
      this,
    );
    actorRole = _is.ColumnString(
      'actorRole',
      this,
    );
    action = _is.ColumnString(
      'action',
      this,
    );
    reasoning = _is.ColumnString(
      'reasoning',
      this,
    );
    confidence = _is.ColumnDouble(
      'confidence',
      this,
    );
    ruleFired = _is.ColumnString(
      'ruleFired',
      this,
    );
    inputSnapshot = _is.ColumnString(
      'inputSnapshot',
      this,
    );
    outputSnapshot = _is.ColumnString(
      'outputSnapshot',
      this,
    );
    durationMs = _is.ColumnInt(
      'durationMs',
      this,
      hasDefault: true,
    );
    prevHash = _is.ColumnString(
      'prevHash',
      this,
    );
    entryHash = _is.ColumnString(
      'entryHash',
      this,
    );
    signatureJson = _is.ColumnString(
      'signatureJson',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final AuditEntryUpdateTable updateTable;

  late final _is.ColumnInt workspaceId;

  late final _is.ColumnInt seq;

  late final _is.ColumnInt invoiceId;

  late final _is.ColumnString actor;

  late final _is.ColumnString actorRole;

  late final _is.ColumnString action;

  late final _is.ColumnString reasoning;

  late final _is.ColumnDouble confidence;

  late final _is.ColumnString ruleFired;

  late final _is.ColumnString inputSnapshot;

  late final _is.ColumnString outputSnapshot;

  late final _is.ColumnInt durationMs;

  late final _is.ColumnString prevHash;

  late final _is.ColumnString entryHash;

  late final _is.ColumnString signatureJson;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    workspaceId,
    seq,
    invoiceId,
    actor,
    actorRole,
    action,
    reasoning,
    confidence,
    ruleFired,
    inputSnapshot,
    outputSnapshot,
    durationMs,
    prevHash,
    entryHash,
    signatureJson,
    createdAt,
  ];
}

class AuditEntryInclude extends _is.IncludeObject {
  AuditEntryInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => AuditEntry.t;
}

class AuditEntryIncludeList extends _is.IncludeList {
  AuditEntryIncludeList._({
    _is.WhereExpressionBuilder<AuditEntryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AuditEntry.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => AuditEntry.t;
}

class AuditEntryRepository {
  const AuditEntryRepository._();

  /// Returns a list of [AuditEntry]s matching the given query parameters.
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
  Future<List<AuditEntry>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AuditEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AuditEntryTable>? orderBy,
    _is.OrderByListBuilder<AuditEntryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AuditEntry>(
      where: where?.call(AuditEntry.t),
      orderBy: orderBy?.call(AuditEntry.t),
      orderByList: orderByList?.call(AuditEntry.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [AuditEntry]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `AuditEntry.t`.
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
  _ida.Stream<List<AuditEntry>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AuditEntryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AuditEntryTable>? orderBy,
    _is.OrderByListBuilder<AuditEntryTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<AuditEntry>(
      where: where?.call(AuditEntry.t),
      orderBy: orderBy?.call(AuditEntry.t),
      orderByList: orderByList?.call(AuditEntry.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [AuditEntry] matching the given query parameters.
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
  Future<AuditEntry?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AuditEntryTable>? where,
    int? offset,
    _is.OrderByBuilder<AuditEntryTable>? orderBy,
    _is.OrderByListBuilder<AuditEntryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AuditEntry>(
      where: where?.call(AuditEntry.t),
      orderBy: orderBy?.call(AuditEntry.t),
      orderByList: orderByList?.call(AuditEntry.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AuditEntry] by its [id] or null if no such row exists.
  Future<AuditEntry?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AuditEntry>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AuditEntry]s in the list and returns the inserted rows.
  ///
  /// The returned [AuditEntry]s will have their `id` fields set.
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
  Future<List<AuditEntry>> insert(
    _is.DatabaseSession session,
    List<AuditEntry> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<AuditEntry>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [AuditEntry] and returns the inserted row.
  ///
  /// The returned [AuditEntry] will have its `id` field set.
  Future<AuditEntry> insertRow(
    _is.DatabaseSession session,
    AuditEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<AuditEntry>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [AuditEntry]s in the list and returns the resulting rows.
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
  /// The returned [AuditEntry]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AuditEntry>> upsert(
    _is.DatabaseSession session,
    List<AuditEntry> rows, {
    required _is.ColumnSelections<AuditEntryTable> conflictColumns,
    _is.ColumnSelections<AuditEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<AuditEntryTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<AuditEntry>(
      rows,
      conflictColumns: conflictColumns(AuditEntry.t),
      updateColumns: updateColumns?.call(AuditEntry.t),
      updateWhere: updateWhere?.call(AuditEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [AuditEntry] and returns the resulting row.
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
  /// The returned [AuditEntry] will have its `id` field set.
  Future<AuditEntry?> upsertRow(
    _is.DatabaseSession session,
    AuditEntry row, {
    required _is.ColumnSelections<AuditEntryTable> conflictColumns,
    _is.ColumnSelections<AuditEntryTable>? updateColumns,
    _is.WhereExpressionBuilder<AuditEntryTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<AuditEntry>(
      row,
      conflictColumns: conflictColumns(AuditEntry.t),
      updateColumns: updateColumns?.call(AuditEntry.t),
      updateWhere: updateWhere?.call(AuditEntry.t),
      transaction: transaction,
    );
  }

  /// Updates all [AuditEntry]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AuditEntry>> update(
    _is.DatabaseSession session,
    List<AuditEntry> rows, {
    _is.ColumnSelections<AuditEntryTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<AuditEntry>(
      rows,
      columns: columns?.call(AuditEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [AuditEntry]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AuditEntry> updateRow(
    _is.DatabaseSession session,
    AuditEntry row, {
    _is.ColumnSelections<AuditEntryTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<AuditEntry>(
      row,
      columns: columns?.call(AuditEntry.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AuditEntry] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AuditEntry?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<AuditEntryUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<AuditEntry>(
      id,
      columnValues: columnValues(AuditEntry.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AuditEntry]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<AuditEntry>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<AuditEntryUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<AuditEntryTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<AuditEntryTable>? orderBy,
    _is.OrderByListBuilder<AuditEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<AuditEntry>(
      columnValues: columnValues(AuditEntry.t.updateTable),
      where: where(AuditEntry.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AuditEntry.t),
      orderByList: orderByList?.call(AuditEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [AuditEntry]s in the list and returns the deleted rows.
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
  Future<List<AuditEntry>> delete(
    _is.DatabaseSession session,
    List<AuditEntry> rows, {
    _is.OrderByBuilder<AuditEntryTable>? orderBy,
    _is.OrderByListBuilder<AuditEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<AuditEntry>(
      rows,
      orderBy: orderBy?.call(AuditEntry.t),
      orderByList: orderByList?.call(AuditEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [AuditEntry].
  Future<AuditEntry> deleteRow(
    _is.DatabaseSession session,
    AuditEntry row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AuditEntry>(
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
  Future<List<AuditEntry>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AuditEntryTable> where,
    _is.OrderByBuilder<AuditEntryTable>? orderBy,
    _is.OrderByListBuilder<AuditEntryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<AuditEntry>(
      where: where(AuditEntry.t),
      orderBy: orderBy?.call(AuditEntry.t),
      orderByList: orderByList?.call(AuditEntry.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<AuditEntryTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<AuditEntry>(
      where: where?.call(AuditEntry.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AuditEntry] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<AuditEntryTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AuditEntry>(
      where: where(AuditEntry.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
