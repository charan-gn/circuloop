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
import 'package:circuloop_server/src/generated/protocol.dart' as _ig64lulu;
import 'package:serverpod/serverpod.dart' as _is;

abstract class LotEvent
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  LotEvent._({
    this.id,
    required this.lotId,
    required this.eventType,
    required this.actorId,
    required this.seq,
    required this.msgId,
    this.parentLotIds,
    this.childLotIds,
    required this.weightG,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory LotEvent({
    int? id,
    required String lotId,
    required String eventType,
    required String actorId,
    required int seq,
    required String msgId,
    List<String>? parentLotIds,
    List<String>? childLotIds,
    required int weightG,
    DateTime? createdAt,
  }) = _LotEventImpl;

  factory LotEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return LotEvent(
      id: jsonSerialization['id'] as int?,
      lotId: jsonSerialization['lotId'] as String,
      eventType: jsonSerialization['eventType'] as String,
      actorId: jsonSerialization['actorId'] as String,
      seq: jsonSerialization['seq'] as int,
      msgId: jsonSerialization['msgId'] as String,
      parentLotIds: jsonSerialization['parentLotIds'] == null
          ? null
          : _ig64lulu.Protocol().deserialize<List<String>>(
              jsonSerialization['parentLotIds'],
            ),
      childLotIds: jsonSerialization['childLotIds'] == null
          ? null
          : _ig64lulu.Protocol().deserialize<List<String>>(
              jsonSerialization['childLotIds'],
            ),
      weightG: jsonSerialization['weightG'] as int,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = LotEventTable();

  static const db = LotEventRepository._();

  @override
  int? id;

  String lotId;

  String eventType;

  String actorId;

  int seq;

  String msgId;

  List<String>? parentLotIds;

  List<String>? childLotIds;

  int weightG;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [LotEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  LotEvent copyWith({
    int? id,
    String? lotId,
    String? eventType,
    String? actorId,
    int? seq,
    String? msgId,
    List<String>? parentLotIds = const _is.$UndefinedList<String>(),
    List<String>? childLotIds = const _is.$UndefinedList<String>(),
    int? weightG,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LotEvent',
      if (id != null) 'id': id,
      'lotId': lotId,
      'eventType': eventType,
      'actorId': actorId,
      'seq': seq,
      'msgId': msgId,
      if (parentLotIds != null) 'parentLotIds': parentLotIds?.toJson(),
      if (childLotIds != null) 'childLotIds': childLotIds?.toJson(),
      'weightG': weightG,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LotEvent',
      if (id != null) 'id': id,
      'lotId': lotId,
      'eventType': eventType,
      'actorId': actorId,
      'seq': seq,
      'msgId': msgId,
      if (parentLotIds != null) 'parentLotIds': parentLotIds?.toJson(),
      if (childLotIds != null) 'childLotIds': childLotIds?.toJson(),
      'weightG': weightG,
      'createdAt': createdAt.toJson(),
    };
  }

  static LotEventInclude include() {
    return LotEventInclude._();
  }

  static LotEventIncludeList includeList({
    _is.WhereExpressionBuilder<LotEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LotEventTable>? orderBy,
    _is.OrderByListBuilder<LotEventTable>? orderByList,
    LotEventInclude? include,
  }) {
    return LotEventIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LotEvent.t),
      orderByList: orderByList?.call(LotEvent.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LotEventImpl extends LotEvent {
  _LotEventImpl({
    int? id,
    required String lotId,
    required String eventType,
    required String actorId,
    required int seq,
    required String msgId,
    List<String>? parentLotIds,
    List<String>? childLotIds,
    required int weightG,
    DateTime? createdAt,
  }) : super._(
         id: id,
         lotId: lotId,
         eventType: eventType,
         actorId: actorId,
         seq: seq,
         msgId: msgId,
         parentLotIds: parentLotIds,
         childLotIds: childLotIds,
         weightG: weightG,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [LotEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  LotEvent copyWith({
    Object? id = _Undefined,
    String? lotId,
    String? eventType,
    String? actorId,
    int? seq,
    String? msgId,
    List<String>? parentLotIds = const _is.$UndefinedList<String>(),
    List<String>? childLotIds = const _is.$UndefinedList<String>(),
    int? weightG,
    DateTime? createdAt,
  }) {
    return LotEvent(
      id: id is int? ? id : this.id,
      lotId: lotId ?? this.lotId,
      eventType: eventType ?? this.eventType,
      actorId: actorId ?? this.actorId,
      seq: seq ?? this.seq,
      msgId: msgId ?? this.msgId,
      parentLotIds: parentLotIds is _is.UndefinedSentinel
          ? this.parentLotIds?.map((e0) => e0).toList()
          : parentLotIds,
      childLotIds: childLotIds is _is.UndefinedSentinel
          ? this.childLotIds?.map((e0) => e0).toList()
          : childLotIds,
      weightG: weightG ?? this.weightG,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class LotEventUpdateTable extends _is.UpdateTable<LotEventTable> {
  LotEventUpdateTable(super.table);

  _is.ColumnValue<String, String> lotId(String value) =>
      _is.ColumnValue(table.lotId, value);

  _is.ColumnValue<String, String> eventType(String value) =>
      _is.ColumnValue(table.eventType, value);

  _is.ColumnValue<String, String> actorId(String value) =>
      _is.ColumnValue(table.actorId, value);

  _is.ColumnValue<int, int> seq(int value) => _is.ColumnValue(table.seq, value);

  _is.ColumnValue<String, String> msgId(String value) =>
      _is.ColumnValue(table.msgId, value);

  _is.ColumnValue<List<String>, List<String>> parentLotIds(
    List<String>? value,
  ) => _is.ColumnValue(table.parentLotIds, value);

  _is.ColumnValue<List<String>, List<String>> childLotIds(
    List<String>? value,
  ) => _is.ColumnValue(table.childLotIds, value);

  _is.ColumnValue<int, int> weightG(int value) =>
      _is.ColumnValue(table.weightG, value);

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(table.createdAt, value);
}

class LotEventTable extends _is.Table<int?> {
  LotEventTable({super.tableRelation}) : super(tableName: 'lot_event') {
    updateTable = LotEventUpdateTable(this);
    lotId = _is.ColumnString('lotId', this);
    eventType = _is.ColumnString('eventType', this);
    actorId = _is.ColumnString('actorId', this);
    seq = _is.ColumnInt('seq', this);
    msgId = _is.ColumnString('msgId', this);
    parentLotIds = _is.ColumnSerializable<List<String>>('parentLotIds', this);
    childLotIds = _is.ColumnSerializable<List<String>>('childLotIds', this);
    weightG = _is.ColumnInt('weightG', this);
    createdAt = _is.ColumnDateTime('createdAt', this, hasDefault: true);
  }

  late final LotEventUpdateTable updateTable;

  late final _is.ColumnString lotId;

  late final _is.ColumnString eventType;

  late final _is.ColumnString actorId;

  late final _is.ColumnInt seq;

  late final _is.ColumnString msgId;

  late final _is.ColumnSerializable<List<String>> parentLotIds;

  late final _is.ColumnSerializable<List<String>> childLotIds;

  late final _is.ColumnInt weightG;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    lotId,
    eventType,
    actorId,
    seq,
    msgId,
    parentLotIds,
    childLotIds,
    weightG,
    createdAt,
  ];
}

class LotEventInclude extends _is.IncludeObject {
  LotEventInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => LotEvent.t;
}

class LotEventIncludeList extends _is.IncludeList {
  LotEventIncludeList._({
    _is.WhereExpressionBuilder<LotEventTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(LotEvent.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => LotEvent.t;
}

class LotEventRepository {
  const LotEventRepository._();

  /// Returns a list of [LotEvent]s matching the given query parameters.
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
  Future<List<LotEvent>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LotEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LotEventTable>? orderBy,
    _is.OrderByListBuilder<LotEventTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<LotEvent>(
      where: where?.call(LotEvent.t),
      orderBy: orderBy?.call(LotEvent.t),
      orderByList: orderByList?.call(LotEvent.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [LotEvent]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `LotEvent.t`.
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
  _ida.Stream<List<LotEvent>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LotEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LotEventTable>? orderBy,
    _is.OrderByListBuilder<LotEventTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<LotEvent>(
      where: where?.call(LotEvent.t),
      orderBy: orderBy?.call(LotEvent.t),
      orderByList: orderByList?.call(LotEvent.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [LotEvent] matching the given query parameters.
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
  Future<LotEvent?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LotEventTable>? where,
    int? offset,
    _is.OrderByBuilder<LotEventTable>? orderBy,
    _is.OrderByListBuilder<LotEventTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<LotEvent>(
      where: where?.call(LotEvent.t),
      orderBy: orderBy?.call(LotEvent.t),
      orderByList: orderByList?.call(LotEvent.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [LotEvent] by its [id] or null if no such row exists.
  Future<LotEvent?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<LotEvent>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [LotEvent]s in the list and returns the inserted rows.
  ///
  /// The returned [LotEvent]s will have their `id` fields set.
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
  Future<List<LotEvent>> insert(
    _is.DatabaseSession session,
    List<LotEvent> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<LotEvent>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [LotEvent] and returns the inserted row.
  ///
  /// The returned [LotEvent] will have its `id` field set.
  Future<LotEvent> insertRow(
    _is.DatabaseSession session,
    LotEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<LotEvent>(row, transaction: transaction);
  }

  /// Upserts all [LotEvent]s in the list and returns the resulting rows.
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
  /// The returned [LotEvent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LotEvent>> upsert(
    _is.DatabaseSession session,
    List<LotEvent> rows, {
    required _is.ColumnSelections<LotEventTable> conflictColumns,
    _is.ColumnSelections<LotEventTable>? updateColumns,
    _is.WhereExpressionBuilder<LotEventTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<LotEvent>(
      rows,
      conflictColumns: conflictColumns(LotEvent.t),
      updateColumns: updateColumns?.call(LotEvent.t),
      updateWhere: updateWhere?.call(LotEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [LotEvent] and returns the resulting row.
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
  /// The returned [LotEvent] will have its `id` field set.
  Future<LotEvent?> upsertRow(
    _is.DatabaseSession session,
    LotEvent row, {
    required _is.ColumnSelections<LotEventTable> conflictColumns,
    _is.ColumnSelections<LotEventTable>? updateColumns,
    _is.WhereExpressionBuilder<LotEventTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<LotEvent>(
      row,
      conflictColumns: conflictColumns(LotEvent.t),
      updateColumns: updateColumns?.call(LotEvent.t),
      updateWhere: updateWhere?.call(LotEvent.t),
      transaction: transaction,
    );
  }

  /// Updates all [LotEvent]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LotEvent>> update(
    _is.DatabaseSession session,
    List<LotEvent> rows, {
    _is.ColumnSelections<LotEventTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<LotEvent>(
      rows,
      columns: columns?.call(LotEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [LotEvent]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<LotEvent> updateRow(
    _is.DatabaseSession session,
    LotEvent row, {
    _is.ColumnSelections<LotEventTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<LotEvent>(
      row,
      columns: columns?.call(LotEvent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LotEvent] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<LotEvent?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<LotEventUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<LotEvent>(
      id,
      columnValues: columnValues(LotEvent.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [LotEvent]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LotEvent>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<LotEventUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<LotEventTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LotEventTable>? orderBy,
    _is.OrderByListBuilder<LotEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<LotEvent>(
      columnValues: columnValues(LotEvent.t.updateTable),
      where: where(LotEvent.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LotEvent.t),
      orderByList: orderByList?.call(LotEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [LotEvent]s in the list and returns the deleted rows.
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
  Future<List<LotEvent>> delete(
    _is.DatabaseSession session,
    List<LotEvent> rows, {
    _is.OrderByBuilder<LotEventTable>? orderBy,
    _is.OrderByListBuilder<LotEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<LotEvent>(
      rows,
      orderBy: orderBy?.call(LotEvent.t),
      orderByList: orderByList?.call(LotEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [LotEvent].
  Future<LotEvent> deleteRow(
    _is.DatabaseSession session,
    LotEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<LotEvent>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LotEvent>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<LotEventTable> where,
    _is.OrderByBuilder<LotEventTable>? orderBy,
    _is.OrderByListBuilder<LotEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<LotEvent>(
      where: where(LotEvent.t),
      orderBy: orderBy?.call(LotEvent.t),
      orderByList: orderByList?.call(LotEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LotEventTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<LotEvent>(
      where: where?.call(LotEvent.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [LotEvent] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<LotEventTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<LotEvent>(
      where: where(LotEvent.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
