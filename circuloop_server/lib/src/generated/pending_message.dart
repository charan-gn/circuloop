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

abstract class PendingMessage
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  PendingMessage._({
    this.id,
    required this.msgId,
    required this.missingDependency,
    int? retryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : retryCount = retryCount ?? 0,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory PendingMessage({
    int? id,
    required String msgId,
    required String missingDependency,
    int? retryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _PendingMessageImpl;

  factory PendingMessage.fromJson(Map<String, dynamic> jsonSerialization) {
    return PendingMessage(
      id: jsonSerialization['id'] as int?,
      msgId: jsonSerialization['msgId'] as String,
      missingDependency: jsonSerialization['missingDependency'] as String,
      retryCount: jsonSerialization['retryCount'] as int?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = PendingMessageTable();

  static const db = PendingMessageRepository._();

  @override
  int? id;

  String msgId;

  String missingDependency;

  int retryCount;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PendingMessage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PendingMessage copyWith({
    int? id,
    String? msgId,
    String? missingDependency,
    int? retryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PendingMessage',
      if (id != null) 'id': id,
      'msgId': msgId,
      'missingDependency': missingDependency,
      'retryCount': retryCount,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PendingMessage',
      if (id != null) 'id': id,
      'msgId': msgId,
      'missingDependency': missingDependency,
      'retryCount': retryCount,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static PendingMessageInclude include() {
    return PendingMessageInclude._();
  }

  static PendingMessageIncludeList includeList({
    _is.WhereExpressionBuilder<PendingMessageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PendingMessageTable>? orderBy,
    _is.OrderByListBuilder<PendingMessageTable>? orderByList,
    PendingMessageInclude? include,
  }) {
    return PendingMessageIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PendingMessage.t),
      orderByList: orderByList?.call(PendingMessage.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PendingMessageImpl extends PendingMessage {
  _PendingMessageImpl({
    int? id,
    required String msgId,
    required String missingDependency,
    int? retryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         msgId: msgId,
         missingDependency: missingDependency,
         retryCount: retryCount,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [PendingMessage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PendingMessage copyWith({
    Object? id = _Undefined,
    String? msgId,
    String? missingDependency,
    int? retryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PendingMessage(
      id: id is int? ? id : this.id,
      msgId: msgId ?? this.msgId,
      missingDependency: missingDependency ?? this.missingDependency,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class PendingMessageUpdateTable extends _is.UpdateTable<PendingMessageTable> {
  PendingMessageUpdateTable(super.table);

  _is.ColumnValue<String, String> msgId(String value) =>
      _is.ColumnValue(table.msgId, value);

  _is.ColumnValue<String, String> missingDependency(String value) =>
      _is.ColumnValue(table.missingDependency, value);

  _is.ColumnValue<int, int> retryCount(int value) =>
      _is.ColumnValue(table.retryCount, value);

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(table.createdAt, value);

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(table.updatedAt, value);
}

class PendingMessageTable extends _is.Table<int?> {
  PendingMessageTable({super.tableRelation})
    : super(tableName: 'pending_message') {
    updateTable = PendingMessageUpdateTable(this);
    msgId = _is.ColumnString('msgId', this);
    missingDependency = _is.ColumnString('missingDependency', this);
    retryCount = _is.ColumnInt('retryCount', this, hasDefault: true);
    createdAt = _is.ColumnDateTime('createdAt', this, hasDefault: true);
    updatedAt = _is.ColumnDateTime('updatedAt', this, hasDefault: true);
  }

  late final PendingMessageUpdateTable updateTable;

  late final _is.ColumnString msgId;

  late final _is.ColumnString missingDependency;

  late final _is.ColumnInt retryCount;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    msgId,
    missingDependency,
    retryCount,
    createdAt,
    updatedAt,
  ];
}

class PendingMessageInclude extends _is.IncludeObject {
  PendingMessageInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PendingMessage.t;
}

class PendingMessageIncludeList extends _is.IncludeList {
  PendingMessageIncludeList._({
    _is.WhereExpressionBuilder<PendingMessageTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PendingMessage.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PendingMessage.t;
}

class PendingMessageRepository {
  const PendingMessageRepository._();

  /// Returns a list of [PendingMessage]s matching the given query parameters.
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
  Future<List<PendingMessage>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PendingMessageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PendingMessageTable>? orderBy,
    _is.OrderByListBuilder<PendingMessageTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PendingMessage>(
      where: where?.call(PendingMessage.t),
      orderBy: orderBy?.call(PendingMessage.t),
      orderByList: orderByList?.call(PendingMessage.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PendingMessage]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PendingMessage.t`.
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
  _ida.Stream<List<PendingMessage>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PendingMessageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PendingMessageTable>? orderBy,
    _is.OrderByListBuilder<PendingMessageTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PendingMessage>(
      where: where?.call(PendingMessage.t),
      orderBy: orderBy?.call(PendingMessage.t),
      orderByList: orderByList?.call(PendingMessage.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PendingMessage] matching the given query parameters.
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
  Future<PendingMessage?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PendingMessageTable>? where,
    int? offset,
    _is.OrderByBuilder<PendingMessageTable>? orderBy,
    _is.OrderByListBuilder<PendingMessageTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PendingMessage>(
      where: where?.call(PendingMessage.t),
      orderBy: orderBy?.call(PendingMessage.t),
      orderByList: orderByList?.call(PendingMessage.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PendingMessage] by its [id] or null if no such row exists.
  Future<PendingMessage?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PendingMessage>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PendingMessage]s in the list and returns the inserted rows.
  ///
  /// The returned [PendingMessage]s will have their `id` fields set.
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
  Future<List<PendingMessage>> insert(
    _is.DatabaseSession session,
    List<PendingMessage> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PendingMessage>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PendingMessage] and returns the inserted row.
  ///
  /// The returned [PendingMessage] will have its `id` field set.
  Future<PendingMessage> insertRow(
    _is.DatabaseSession session,
    PendingMessage row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PendingMessage>(row, transaction: transaction);
  }

  /// Upserts all [PendingMessage]s in the list and returns the resulting rows.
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
  /// The returned [PendingMessage]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PendingMessage>> upsert(
    _is.DatabaseSession session,
    List<PendingMessage> rows, {
    required _is.ColumnSelections<PendingMessageTable> conflictColumns,
    _is.ColumnSelections<PendingMessageTable>? updateColumns,
    _is.WhereExpressionBuilder<PendingMessageTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PendingMessage>(
      rows,
      conflictColumns: conflictColumns(PendingMessage.t),
      updateColumns: updateColumns?.call(PendingMessage.t),
      updateWhere: updateWhere?.call(PendingMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PendingMessage] and returns the resulting row.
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
  /// The returned [PendingMessage] will have its `id` field set.
  Future<PendingMessage?> upsertRow(
    _is.DatabaseSession session,
    PendingMessage row, {
    required _is.ColumnSelections<PendingMessageTable> conflictColumns,
    _is.ColumnSelections<PendingMessageTable>? updateColumns,
    _is.WhereExpressionBuilder<PendingMessageTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PendingMessage>(
      row,
      conflictColumns: conflictColumns(PendingMessage.t),
      updateColumns: updateColumns?.call(PendingMessage.t),
      updateWhere: updateWhere?.call(PendingMessage.t),
      transaction: transaction,
    );
  }

  /// Updates all [PendingMessage]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PendingMessage>> update(
    _is.DatabaseSession session,
    List<PendingMessage> rows, {
    _is.ColumnSelections<PendingMessageTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PendingMessage>(
      rows,
      columns: columns?.call(PendingMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PendingMessage]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PendingMessage> updateRow(
    _is.DatabaseSession session,
    PendingMessage row, {
    _is.ColumnSelections<PendingMessageTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PendingMessage>(
      row,
      columns: columns?.call(PendingMessage.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PendingMessage] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PendingMessage?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PendingMessageUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PendingMessage>(
      id,
      columnValues: columnValues(PendingMessage.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PendingMessage]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PendingMessage>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PendingMessageUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<PendingMessageTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PendingMessageTable>? orderBy,
    _is.OrderByListBuilder<PendingMessageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PendingMessage>(
      columnValues: columnValues(PendingMessage.t.updateTable),
      where: where(PendingMessage.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PendingMessage.t),
      orderByList: orderByList?.call(PendingMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PendingMessage]s in the list and returns the deleted rows.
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
  Future<List<PendingMessage>> delete(
    _is.DatabaseSession session,
    List<PendingMessage> rows, {
    _is.OrderByBuilder<PendingMessageTable>? orderBy,
    _is.OrderByListBuilder<PendingMessageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PendingMessage>(
      rows,
      orderBy: orderBy?.call(PendingMessage.t),
      orderByList: orderByList?.call(PendingMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PendingMessage].
  Future<PendingMessage> deleteRow(
    _is.DatabaseSession session,
    PendingMessage row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PendingMessage>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PendingMessage>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PendingMessageTable> where,
    _is.OrderByBuilder<PendingMessageTable>? orderBy,
    _is.OrderByListBuilder<PendingMessageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PendingMessage>(
      where: where(PendingMessage.t),
      orderBy: orderBy?.call(PendingMessage.t),
      orderByList: orderByList?.call(PendingMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PendingMessageTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PendingMessage>(
      where: where?.call(PendingMessage.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PendingMessage] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PendingMessageTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PendingMessage>(
      where: where(PendingMessage.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
