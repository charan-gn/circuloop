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

abstract class OutboxMessage
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  OutboxMessage._({
    this.id,
    required this.noticeId,
    required this.actorId,
    required this.kind,
    required this.payload,
    bool? delivered,
    DateTime? createdAt,
  }) : delivered = delivered ?? false,
       createdAt = createdAt ?? DateTime.now();

  factory OutboxMessage({
    int? id,
    required int noticeId,
    required String actorId,
    required int kind,
    required String payload,
    bool? delivered,
    DateTime? createdAt,
  }) = _OutboxMessageImpl;

  factory OutboxMessage.fromJson(Map<String, dynamic> jsonSerialization) {
    return OutboxMessage(
      id: jsonSerialization['id'] as int?,
      noticeId: jsonSerialization['noticeId'] as int,
      actorId: jsonSerialization['actorId'] as String,
      kind: jsonSerialization['kind'] as int,
      payload: jsonSerialization['payload'] as String,
      delivered: jsonSerialization['delivered'] == null
          ? null
          : _is.BoolJsonExtension.fromJson(jsonSerialization['delivered']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = OutboxMessageTable();

  static const db = OutboxMessageRepository._();

  @override
  int? id;

  int noticeId;

  String actorId;

  int kind;

  String payload;

  bool delivered;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [OutboxMessage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  OutboxMessage copyWith({
    int? id,
    int? noticeId,
    String? actorId,
    int? kind,
    String? payload,
    bool? delivered,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OutboxMessage',
      if (id != null) 'id': id,
      'noticeId': noticeId,
      'actorId': actorId,
      'kind': kind,
      'payload': payload,
      'delivered': delivered,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OutboxMessage',
      if (id != null) 'id': id,
      'noticeId': noticeId,
      'actorId': actorId,
      'kind': kind,
      'payload': payload,
      'delivered': delivered,
      'createdAt': createdAt.toJson(),
    };
  }

  static OutboxMessageInclude include() {
    return OutboxMessageInclude._();
  }

  static OutboxMessageIncludeList includeList({
    _is.WhereExpressionBuilder<OutboxMessageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OutboxMessageTable>? orderBy,
    _is.OrderByListBuilder<OutboxMessageTable>? orderByList,
    OutboxMessageInclude? include,
  }) {
    return OutboxMessageIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(OutboxMessage.t),
      orderByList: orderByList?.call(OutboxMessage.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OutboxMessageImpl extends OutboxMessage {
  _OutboxMessageImpl({
    int? id,
    required int noticeId,
    required String actorId,
    required int kind,
    required String payload,
    bool? delivered,
    DateTime? createdAt,
  }) : super._(
         id: id,
         noticeId: noticeId,
         actorId: actorId,
         kind: kind,
         payload: payload,
         delivered: delivered,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [OutboxMessage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  OutboxMessage copyWith({
    Object? id = _Undefined,
    int? noticeId,
    String? actorId,
    int? kind,
    String? payload,
    bool? delivered,
    DateTime? createdAt,
  }) {
    return OutboxMessage(
      id: id is int? ? id : this.id,
      noticeId: noticeId ?? this.noticeId,
      actorId: actorId ?? this.actorId,
      kind: kind ?? this.kind,
      payload: payload ?? this.payload,
      delivered: delivered ?? this.delivered,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class OutboxMessageUpdateTable extends _is.UpdateTable<OutboxMessageTable> {
  OutboxMessageUpdateTable(super.table);

  _is.ColumnValue<int, int> noticeId(int value) =>
      _is.ColumnValue(table.noticeId, value);

  _is.ColumnValue<String, String> actorId(String value) =>
      _is.ColumnValue(table.actorId, value);

  _is.ColumnValue<int, int> kind(int value) =>
      _is.ColumnValue(table.kind, value);

  _is.ColumnValue<String, String> payload(String value) =>
      _is.ColumnValue(table.payload, value);

  _is.ColumnValue<bool, bool> delivered(bool value) =>
      _is.ColumnValue(table.delivered, value);

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(table.createdAt, value);
}

class OutboxMessageTable extends _is.Table<int?> {
  OutboxMessageTable({super.tableRelation}) : super(tableName: 'outbox') {
    updateTable = OutboxMessageUpdateTable(this);
    noticeId = _is.ColumnInt('noticeId', this);
    actorId = _is.ColumnString('actorId', this);
    kind = _is.ColumnInt('kind', this);
    payload = _is.ColumnString('payload', this);
    delivered = _is.ColumnBool('delivered', this, hasDefault: true);
    createdAt = _is.ColumnDateTime('createdAt', this, hasDefault: true);
  }

  late final OutboxMessageUpdateTable updateTable;

  late final _is.ColumnInt noticeId;

  late final _is.ColumnString actorId;

  late final _is.ColumnInt kind;

  late final _is.ColumnString payload;

  late final _is.ColumnBool delivered;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    noticeId,
    actorId,
    kind,
    payload,
    delivered,
    createdAt,
  ];
}

class OutboxMessageInclude extends _is.IncludeObject {
  OutboxMessageInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => OutboxMessage.t;
}

class OutboxMessageIncludeList extends _is.IncludeList {
  OutboxMessageIncludeList._({
    _is.WhereExpressionBuilder<OutboxMessageTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(OutboxMessage.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => OutboxMessage.t;
}

class OutboxMessageRepository {
  const OutboxMessageRepository._();

  /// Returns a list of [OutboxMessage]s matching the given query parameters.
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
  Future<List<OutboxMessage>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OutboxMessageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OutboxMessageTable>? orderBy,
    _is.OrderByListBuilder<OutboxMessageTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<OutboxMessage>(
      where: where?.call(OutboxMessage.t),
      orderBy: orderBy?.call(OutboxMessage.t),
      orderByList: orderByList?.call(OutboxMessage.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [OutboxMessage]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `OutboxMessage.t`.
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
  _ida.Stream<List<OutboxMessage>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OutboxMessageTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OutboxMessageTable>? orderBy,
    _is.OrderByListBuilder<OutboxMessageTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<OutboxMessage>(
      where: where?.call(OutboxMessage.t),
      orderBy: orderBy?.call(OutboxMessage.t),
      orderByList: orderByList?.call(OutboxMessage.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [OutboxMessage] matching the given query parameters.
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
  Future<OutboxMessage?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OutboxMessageTable>? where,
    int? offset,
    _is.OrderByBuilder<OutboxMessageTable>? orderBy,
    _is.OrderByListBuilder<OutboxMessageTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<OutboxMessage>(
      where: where?.call(OutboxMessage.t),
      orderBy: orderBy?.call(OutboxMessage.t),
      orderByList: orderByList?.call(OutboxMessage.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [OutboxMessage] by its [id] or null if no such row exists.
  Future<OutboxMessage?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<OutboxMessage>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [OutboxMessage]s in the list and returns the inserted rows.
  ///
  /// The returned [OutboxMessage]s will have their `id` fields set.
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
  Future<List<OutboxMessage>> insert(
    _is.DatabaseSession session,
    List<OutboxMessage> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<OutboxMessage>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [OutboxMessage] and returns the inserted row.
  ///
  /// The returned [OutboxMessage] will have its `id` field set.
  Future<OutboxMessage> insertRow(
    _is.DatabaseSession session,
    OutboxMessage row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<OutboxMessage>(row, transaction: transaction);
  }

  /// Upserts all [OutboxMessage]s in the list and returns the resulting rows.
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
  /// The returned [OutboxMessage]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OutboxMessage>> upsert(
    _is.DatabaseSession session,
    List<OutboxMessage> rows, {
    required _is.ColumnSelections<OutboxMessageTable> conflictColumns,
    _is.ColumnSelections<OutboxMessageTable>? updateColumns,
    _is.WhereExpressionBuilder<OutboxMessageTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<OutboxMessage>(
      rows,
      conflictColumns: conflictColumns(OutboxMessage.t),
      updateColumns: updateColumns?.call(OutboxMessage.t),
      updateWhere: updateWhere?.call(OutboxMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [OutboxMessage] and returns the resulting row.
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
  /// The returned [OutboxMessage] will have its `id` field set.
  Future<OutboxMessage?> upsertRow(
    _is.DatabaseSession session,
    OutboxMessage row, {
    required _is.ColumnSelections<OutboxMessageTable> conflictColumns,
    _is.ColumnSelections<OutboxMessageTable>? updateColumns,
    _is.WhereExpressionBuilder<OutboxMessageTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<OutboxMessage>(
      row,
      conflictColumns: conflictColumns(OutboxMessage.t),
      updateColumns: updateColumns?.call(OutboxMessage.t),
      updateWhere: updateWhere?.call(OutboxMessage.t),
      transaction: transaction,
    );
  }

  /// Updates all [OutboxMessage]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OutboxMessage>> update(
    _is.DatabaseSession session,
    List<OutboxMessage> rows, {
    _is.ColumnSelections<OutboxMessageTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<OutboxMessage>(
      rows,
      columns: columns?.call(OutboxMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [OutboxMessage]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<OutboxMessage> updateRow(
    _is.DatabaseSession session,
    OutboxMessage row, {
    _is.ColumnSelections<OutboxMessageTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<OutboxMessage>(
      row,
      columns: columns?.call(OutboxMessage.t),
      transaction: transaction,
    );
  }

  /// Updates a single [OutboxMessage] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<OutboxMessage?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<OutboxMessageUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<OutboxMessage>(
      id,
      columnValues: columnValues(OutboxMessage.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [OutboxMessage]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OutboxMessage>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<OutboxMessageUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<OutboxMessageTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<OutboxMessageTable>? orderBy,
    _is.OrderByListBuilder<OutboxMessageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<OutboxMessage>(
      columnValues: columnValues(OutboxMessage.t.updateTable),
      where: where(OutboxMessage.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(OutboxMessage.t),
      orderByList: orderByList?.call(OutboxMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [OutboxMessage]s in the list and returns the deleted rows.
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
  Future<List<OutboxMessage>> delete(
    _is.DatabaseSession session,
    List<OutboxMessage> rows, {
    _is.OrderByBuilder<OutboxMessageTable>? orderBy,
    _is.OrderByListBuilder<OutboxMessageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<OutboxMessage>(
      rows,
      orderBy: orderBy?.call(OutboxMessage.t),
      orderByList: orderByList?.call(OutboxMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [OutboxMessage].
  Future<OutboxMessage> deleteRow(
    _is.DatabaseSession session,
    OutboxMessage row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<OutboxMessage>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<OutboxMessage>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<OutboxMessageTable> where,
    _is.OrderByBuilder<OutboxMessageTable>? orderBy,
    _is.OrderByListBuilder<OutboxMessageTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<OutboxMessage>(
      where: where(OutboxMessage.t),
      orderBy: orderBy?.call(OutboxMessage.t),
      orderByList: orderByList?.call(OutboxMessage.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<OutboxMessageTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<OutboxMessage>(
      where: where?.call(OutboxMessage.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [OutboxMessage] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<OutboxMessageTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<OutboxMessage>(
      where: where(OutboxMessage.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
