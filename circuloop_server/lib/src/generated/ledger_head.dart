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

abstract class LedgerHead
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  LedgerHead._({this.id, int? seq, required this.headHash, DateTime? updatedAt})
    : seq = seq ?? 0,
      updatedAt = updatedAt ?? DateTime.now();

  factory LedgerHead({
    int? id,
    int? seq,
    required String headHash,
    DateTime? updatedAt,
  }) = _LedgerHeadImpl;

  factory LedgerHead.fromJson(Map<String, dynamic> jsonSerialization) {
    return LedgerHead(
      id: jsonSerialization['id'] as int?,
      seq: jsonSerialization['seq'] as int?,
      headHash: jsonSerialization['headHash'] as String,
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = LedgerHeadTable();

  static const db = LedgerHeadRepository._();

  @override
  int? id;

  int seq;

  String headHash;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [LedgerHead]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  LedgerHead copyWith({
    int? id,
    int? seq,
    String? headHash,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LedgerHead',
      if (id != null) 'id': id,
      'seq': seq,
      'headHash': headHash,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LedgerHead',
      if (id != null) 'id': id,
      'seq': seq,
      'headHash': headHash,
      'updatedAt': updatedAt.toJson(),
    };
  }

  static LedgerHeadInclude include() {
    return LedgerHeadInclude._();
  }

  static LedgerHeadIncludeList includeList({
    _is.WhereExpressionBuilder<LedgerHeadTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LedgerHeadTable>? orderBy,
    _is.OrderByListBuilder<LedgerHeadTable>? orderByList,
    LedgerHeadInclude? include,
  }) {
    return LedgerHeadIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LedgerHead.t),
      orderByList: orderByList?.call(LedgerHead.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LedgerHeadImpl extends LedgerHead {
  _LedgerHeadImpl({
    int? id,
    int? seq,
    required String headHash,
    DateTime? updatedAt,
  }) : super._(id: id, seq: seq, headHash: headHash, updatedAt: updatedAt);

  /// Returns a shallow copy of this [LedgerHead]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  LedgerHead copyWith({
    Object? id = _Undefined,
    int? seq,
    String? headHash,
    DateTime? updatedAt,
  }) {
    return LedgerHead(
      id: id is int? ? id : this.id,
      seq: seq ?? this.seq,
      headHash: headHash ?? this.headHash,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class LedgerHeadUpdateTable extends _is.UpdateTable<LedgerHeadTable> {
  LedgerHeadUpdateTable(super.table);

  _is.ColumnValue<int, int> seq(int value) => _is.ColumnValue(table.seq, value);

  _is.ColumnValue<String, String> headHash(String value) =>
      _is.ColumnValue(table.headHash, value);

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(table.updatedAt, value);
}

class LedgerHeadTable extends _is.Table<int?> {
  LedgerHeadTable({super.tableRelation}) : super(tableName: 'ledger_head') {
    updateTable = LedgerHeadUpdateTable(this);
    seq = _is.ColumnInt('seq', this, hasDefault: true);
    headHash = _is.ColumnString('headHash', this);
    updatedAt = _is.ColumnDateTime('updatedAt', this, hasDefault: true);
  }

  late final LedgerHeadUpdateTable updateTable;

  late final _is.ColumnInt seq;

  late final _is.ColumnString headHash;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [id, seq, headHash, updatedAt];
}

class LedgerHeadInclude extends _is.IncludeObject {
  LedgerHeadInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => LedgerHead.t;
}

class LedgerHeadIncludeList extends _is.IncludeList {
  LedgerHeadIncludeList._({
    _is.WhereExpressionBuilder<LedgerHeadTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(LedgerHead.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => LedgerHead.t;
}

class LedgerHeadRepository {
  const LedgerHeadRepository._();

  /// Returns a list of [LedgerHead]s matching the given query parameters.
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
  Future<List<LedgerHead>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LedgerHeadTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LedgerHeadTable>? orderBy,
    _is.OrderByListBuilder<LedgerHeadTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<LedgerHead>(
      where: where?.call(LedgerHead.t),
      orderBy: orderBy?.call(LedgerHead.t),
      orderByList: orderByList?.call(LedgerHead.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [LedgerHead]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `LedgerHead.t`.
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
  _ida.Stream<List<LedgerHead>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LedgerHeadTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LedgerHeadTable>? orderBy,
    _is.OrderByListBuilder<LedgerHeadTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<LedgerHead>(
      where: where?.call(LedgerHead.t),
      orderBy: orderBy?.call(LedgerHead.t),
      orderByList: orderByList?.call(LedgerHead.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [LedgerHead] matching the given query parameters.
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
  Future<LedgerHead?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LedgerHeadTable>? where,
    int? offset,
    _is.OrderByBuilder<LedgerHeadTable>? orderBy,
    _is.OrderByListBuilder<LedgerHeadTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<LedgerHead>(
      where: where?.call(LedgerHead.t),
      orderBy: orderBy?.call(LedgerHead.t),
      orderByList: orderByList?.call(LedgerHead.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [LedgerHead] by its [id] or null if no such row exists.
  Future<LedgerHead?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<LedgerHead>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [LedgerHead]s in the list and returns the inserted rows.
  ///
  /// The returned [LedgerHead]s will have their `id` fields set.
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
  Future<List<LedgerHead>> insert(
    _is.DatabaseSession session,
    List<LedgerHead> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<LedgerHead>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [LedgerHead] and returns the inserted row.
  ///
  /// The returned [LedgerHead] will have its `id` field set.
  Future<LedgerHead> insertRow(
    _is.DatabaseSession session,
    LedgerHead row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<LedgerHead>(row, transaction: transaction);
  }

  /// Upserts all [LedgerHead]s in the list and returns the resulting rows.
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
  /// The returned [LedgerHead]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LedgerHead>> upsert(
    _is.DatabaseSession session,
    List<LedgerHead> rows, {
    required _is.ColumnSelections<LedgerHeadTable> conflictColumns,
    _is.ColumnSelections<LedgerHeadTable>? updateColumns,
    _is.WhereExpressionBuilder<LedgerHeadTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<LedgerHead>(
      rows,
      conflictColumns: conflictColumns(LedgerHead.t),
      updateColumns: updateColumns?.call(LedgerHead.t),
      updateWhere: updateWhere?.call(LedgerHead.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [LedgerHead] and returns the resulting row.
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
  /// The returned [LedgerHead] will have its `id` field set.
  Future<LedgerHead?> upsertRow(
    _is.DatabaseSession session,
    LedgerHead row, {
    required _is.ColumnSelections<LedgerHeadTable> conflictColumns,
    _is.ColumnSelections<LedgerHeadTable>? updateColumns,
    _is.WhereExpressionBuilder<LedgerHeadTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<LedgerHead>(
      row,
      conflictColumns: conflictColumns(LedgerHead.t),
      updateColumns: updateColumns?.call(LedgerHead.t),
      updateWhere: updateWhere?.call(LedgerHead.t),
      transaction: transaction,
    );
  }

  /// Updates all [LedgerHead]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LedgerHead>> update(
    _is.DatabaseSession session,
    List<LedgerHead> rows, {
    _is.ColumnSelections<LedgerHeadTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<LedgerHead>(
      rows,
      columns: columns?.call(LedgerHead.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [LedgerHead]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<LedgerHead> updateRow(
    _is.DatabaseSession session,
    LedgerHead row, {
    _is.ColumnSelections<LedgerHeadTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<LedgerHead>(
      row,
      columns: columns?.call(LedgerHead.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LedgerHead] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<LedgerHead?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<LedgerHeadUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<LedgerHead>(
      id,
      columnValues: columnValues(LedgerHead.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [LedgerHead]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LedgerHead>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<LedgerHeadUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<LedgerHeadTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LedgerHeadTable>? orderBy,
    _is.OrderByListBuilder<LedgerHeadTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<LedgerHead>(
      columnValues: columnValues(LedgerHead.t.updateTable),
      where: where(LedgerHead.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LedgerHead.t),
      orderByList: orderByList?.call(LedgerHead.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [LedgerHead]s in the list and returns the deleted rows.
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
  Future<List<LedgerHead>> delete(
    _is.DatabaseSession session,
    List<LedgerHead> rows, {
    _is.OrderByBuilder<LedgerHeadTable>? orderBy,
    _is.OrderByListBuilder<LedgerHeadTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<LedgerHead>(
      rows,
      orderBy: orderBy?.call(LedgerHead.t),
      orderByList: orderByList?.call(LedgerHead.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [LedgerHead].
  Future<LedgerHead> deleteRow(
    _is.DatabaseSession session,
    LedgerHead row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<LedgerHead>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LedgerHead>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<LedgerHeadTable> where,
    _is.OrderByBuilder<LedgerHeadTable>? orderBy,
    _is.OrderByListBuilder<LedgerHeadTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<LedgerHead>(
      where: where(LedgerHead.t),
      orderBy: orderBy?.call(LedgerHead.t),
      orderByList: orderByList?.call(LedgerHead.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LedgerHeadTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<LedgerHead>(
      where: where?.call(LedgerHead.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [LedgerHead] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<LedgerHeadTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<LedgerHead>(
      where: where(LedgerHead.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
