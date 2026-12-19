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

abstract class Checkpoint
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Checkpoint._({
    this.id,
    required this.seq,
    required this.fromSeq,
    required this.merkleRoot,
    required this.headHash,
    required this.signedBytes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Checkpoint({
    int? id,
    required int seq,
    required int fromSeq,
    required String merkleRoot,
    required String headHash,
    required String signedBytes,
    DateTime? createdAt,
  }) = _CheckpointImpl;

  factory Checkpoint.fromJson(Map<String, dynamic> jsonSerialization) {
    return Checkpoint(
      id: jsonSerialization['id'] as int?,
      seq: jsonSerialization['seq'] as int,
      fromSeq: jsonSerialization['fromSeq'] as int,
      merkleRoot: jsonSerialization['merkleRoot'] as String,
      headHash: jsonSerialization['headHash'] as String,
      signedBytes: jsonSerialization['signedBytes'] as String,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = CheckpointTable();

  static const db = CheckpointRepository._();

  @override
  int? id;

  int seq;

  int fromSeq;

  String merkleRoot;

  String headHash;

  String signedBytes;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Checkpoint]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Checkpoint copyWith({
    int? id,
    int? seq,
    int? fromSeq,
    String? merkleRoot,
    String? headHash,
    String? signedBytes,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Checkpoint',
      if (id != null) 'id': id,
      'seq': seq,
      'fromSeq': fromSeq,
      'merkleRoot': merkleRoot,
      'headHash': headHash,
      'signedBytes': signedBytes,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Checkpoint',
      if (id != null) 'id': id,
      'seq': seq,
      'fromSeq': fromSeq,
      'merkleRoot': merkleRoot,
      'headHash': headHash,
      'signedBytes': signedBytes,
      'createdAt': createdAt.toJson(),
    };
  }

  static CheckpointInclude include() {
    return CheckpointInclude._();
  }

  static CheckpointIncludeList includeList({
    _is.WhereExpressionBuilder<CheckpointTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CheckpointTable>? orderBy,
    _is.OrderByListBuilder<CheckpointTable>? orderByList,
    CheckpointInclude? include,
  }) {
    return CheckpointIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Checkpoint.t),
      orderByList: orderByList?.call(Checkpoint.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CheckpointImpl extends Checkpoint {
  _CheckpointImpl({
    int? id,
    required int seq,
    required int fromSeq,
    required String merkleRoot,
    required String headHash,
    required String signedBytes,
    DateTime? createdAt,
  }) : super._(
         id: id,
         seq: seq,
         fromSeq: fromSeq,
         merkleRoot: merkleRoot,
         headHash: headHash,
         signedBytes: signedBytes,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Checkpoint]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Checkpoint copyWith({
    Object? id = _Undefined,
    int? seq,
    int? fromSeq,
    String? merkleRoot,
    String? headHash,
    String? signedBytes,
    DateTime? createdAt,
  }) {
    return Checkpoint(
      id: id is int? ? id : this.id,
      seq: seq ?? this.seq,
      fromSeq: fromSeq ?? this.fromSeq,
      merkleRoot: merkleRoot ?? this.merkleRoot,
      headHash: headHash ?? this.headHash,
      signedBytes: signedBytes ?? this.signedBytes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class CheckpointUpdateTable extends _is.UpdateTable<CheckpointTable> {
  CheckpointUpdateTable(super.table);

  _is.ColumnValue<int, int> seq(int value) => _is.ColumnValue(table.seq, value);

  _is.ColumnValue<int, int> fromSeq(int value) =>
      _is.ColumnValue(table.fromSeq, value);

  _is.ColumnValue<String, String> merkleRoot(String value) =>
      _is.ColumnValue(table.merkleRoot, value);

  _is.ColumnValue<String, String> headHash(String value) =>
      _is.ColumnValue(table.headHash, value);

  _is.ColumnValue<String, String> signedBytes(String value) =>
      _is.ColumnValue(table.signedBytes, value);

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(table.createdAt, value);
}

class CheckpointTable extends _is.Table<int?> {
  CheckpointTable({super.tableRelation}) : super(tableName: 'checkpoint') {
    updateTable = CheckpointUpdateTable(this);
    seq = _is.ColumnInt('seq', this);
    fromSeq = _is.ColumnInt('fromSeq', this);
    merkleRoot = _is.ColumnString('merkleRoot', this);
    headHash = _is.ColumnString('headHash', this);
    signedBytes = _is.ColumnString('signedBytes', this);
    createdAt = _is.ColumnDateTime('createdAt', this, hasDefault: true);
  }

  late final CheckpointUpdateTable updateTable;

  late final _is.ColumnInt seq;

  late final _is.ColumnInt fromSeq;

  late final _is.ColumnString merkleRoot;

  late final _is.ColumnString headHash;

  late final _is.ColumnString signedBytes;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    seq,
    fromSeq,
    merkleRoot,
    headHash,
    signedBytes,
    createdAt,
  ];
}

class CheckpointInclude extends _is.IncludeObject {
  CheckpointInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Checkpoint.t;
}

class CheckpointIncludeList extends _is.IncludeList {
  CheckpointIncludeList._({
    _is.WhereExpressionBuilder<CheckpointTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Checkpoint.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Checkpoint.t;
}

class CheckpointRepository {
  const CheckpointRepository._();

  /// Returns a list of [Checkpoint]s matching the given query parameters.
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
  Future<List<Checkpoint>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CheckpointTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CheckpointTable>? orderBy,
    _is.OrderByListBuilder<CheckpointTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Checkpoint>(
      where: where?.call(Checkpoint.t),
      orderBy: orderBy?.call(Checkpoint.t),
      orderByList: orderByList?.call(Checkpoint.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Checkpoint]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Checkpoint.t`.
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
  _ida.Stream<List<Checkpoint>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CheckpointTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CheckpointTable>? orderBy,
    _is.OrderByListBuilder<CheckpointTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Checkpoint>(
      where: where?.call(Checkpoint.t),
      orderBy: orderBy?.call(Checkpoint.t),
      orderByList: orderByList?.call(Checkpoint.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Checkpoint] matching the given query parameters.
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
  Future<Checkpoint?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CheckpointTable>? where,
    int? offset,
    _is.OrderByBuilder<CheckpointTable>? orderBy,
    _is.OrderByListBuilder<CheckpointTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Checkpoint>(
      where: where?.call(Checkpoint.t),
      orderBy: orderBy?.call(Checkpoint.t),
      orderByList: orderByList?.call(Checkpoint.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Checkpoint] by its [id] or null if no such row exists.
  Future<Checkpoint?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Checkpoint>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Checkpoint]s in the list and returns the inserted rows.
  ///
  /// The returned [Checkpoint]s will have their `id` fields set.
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
  Future<List<Checkpoint>> insert(
    _is.DatabaseSession session,
    List<Checkpoint> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Checkpoint>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Checkpoint] and returns the inserted row.
  ///
  /// The returned [Checkpoint] will have its `id` field set.
  Future<Checkpoint> insertRow(
    _is.DatabaseSession session,
    Checkpoint row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Checkpoint>(row, transaction: transaction);
  }

  /// Upserts all [Checkpoint]s in the list and returns the resulting rows.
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
  /// The returned [Checkpoint]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Checkpoint>> upsert(
    _is.DatabaseSession session,
    List<Checkpoint> rows, {
    required _is.ColumnSelections<CheckpointTable> conflictColumns,
    _is.ColumnSelections<CheckpointTable>? updateColumns,
    _is.WhereExpressionBuilder<CheckpointTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Checkpoint>(
      rows,
      conflictColumns: conflictColumns(Checkpoint.t),
      updateColumns: updateColumns?.call(Checkpoint.t),
      updateWhere: updateWhere?.call(Checkpoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Checkpoint] and returns the resulting row.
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
  /// The returned [Checkpoint] will have its `id` field set.
  Future<Checkpoint?> upsertRow(
    _is.DatabaseSession session,
    Checkpoint row, {
    required _is.ColumnSelections<CheckpointTable> conflictColumns,
    _is.ColumnSelections<CheckpointTable>? updateColumns,
    _is.WhereExpressionBuilder<CheckpointTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Checkpoint>(
      row,
      conflictColumns: conflictColumns(Checkpoint.t),
      updateColumns: updateColumns?.call(Checkpoint.t),
      updateWhere: updateWhere?.call(Checkpoint.t),
      transaction: transaction,
    );
  }

  /// Updates all [Checkpoint]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Checkpoint>> update(
    _is.DatabaseSession session,
    List<Checkpoint> rows, {
    _is.ColumnSelections<CheckpointTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Checkpoint>(
      rows,
      columns: columns?.call(Checkpoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Checkpoint]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Checkpoint> updateRow(
    _is.DatabaseSession session,
    Checkpoint row, {
    _is.ColumnSelections<CheckpointTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Checkpoint>(
      row,
      columns: columns?.call(Checkpoint.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Checkpoint] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Checkpoint?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<CheckpointUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Checkpoint>(
      id,
      columnValues: columnValues(Checkpoint.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Checkpoint]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Checkpoint>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CheckpointUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<CheckpointTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CheckpointTable>? orderBy,
    _is.OrderByListBuilder<CheckpointTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Checkpoint>(
      columnValues: columnValues(Checkpoint.t.updateTable),
      where: where(Checkpoint.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Checkpoint.t),
      orderByList: orderByList?.call(Checkpoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Checkpoint]s in the list and returns the deleted rows.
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
  Future<List<Checkpoint>> delete(
    _is.DatabaseSession session,
    List<Checkpoint> rows, {
    _is.OrderByBuilder<CheckpointTable>? orderBy,
    _is.OrderByListBuilder<CheckpointTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Checkpoint>(
      rows,
      orderBy: orderBy?.call(Checkpoint.t),
      orderByList: orderByList?.call(Checkpoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Checkpoint].
  Future<Checkpoint> deleteRow(
    _is.DatabaseSession session,
    Checkpoint row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Checkpoint>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Checkpoint>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CheckpointTable> where,
    _is.OrderByBuilder<CheckpointTable>? orderBy,
    _is.OrderByListBuilder<CheckpointTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Checkpoint>(
      where: where(Checkpoint.t),
      orderBy: orderBy?.call(Checkpoint.t),
      orderByList: orderByList?.call(Checkpoint.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CheckpointTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Checkpoint>(
      where: where?.call(Checkpoint.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Checkpoint] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CheckpointTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Checkpoint>(
      where: where(Checkpoint.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
