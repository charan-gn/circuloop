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

abstract class Receipt
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Receipt._({
    this.id,
    required this.msgId,
    required this.status,
    required this.reason,
    required this.seq,
    required this.head8,
    required this.type,
    required this.actorId,
    required this.signedBytes,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory Receipt({
    int? id,
    required String msgId,
    required int status,
    required int reason,
    required int seq,
    required String head8,
    required int type,
    required String actorId,
    required String signedBytes,
    DateTime? updatedAt,
  }) = _ReceiptImpl;

  factory Receipt.fromJson(Map<String, dynamic> jsonSerialization) {
    return Receipt(
      id: jsonSerialization['id'] as int?,
      msgId: jsonSerialization['msgId'] as String,
      status: jsonSerialization['status'] as int,
      reason: jsonSerialization['reason'] as int,
      seq: jsonSerialization['seq'] as int,
      head8: jsonSerialization['head8'] as String,
      type: jsonSerialization['type'] as int,
      actorId: jsonSerialization['actorId'] as String,
      signedBytes: jsonSerialization['signedBytes'] as String,
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = ReceiptTable();

  static const db = ReceiptRepository._();

  @override
  int? id;

  String msgId;

  int status;

  int reason;

  int seq;

  String head8;

  int type;

  String actorId;

  String signedBytes;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Receipt]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Receipt copyWith({
    int? id,
    String? msgId,
    int? status,
    int? reason,
    int? seq,
    String? head8,
    int? type,
    String? actorId,
    String? signedBytes,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Receipt',
      if (id != null) 'id': id,
      'msgId': msgId,
      'status': status,
      'reason': reason,
      'seq': seq,
      'head8': head8,
      'type': type,
      'actorId': actorId,
      'signedBytes': signedBytes,
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Receipt',
      if (id != null) 'id': id,
      'msgId': msgId,
      'status': status,
      'reason': reason,
      'seq': seq,
      'head8': head8,
      'type': type,
      'actorId': actorId,
      'signedBytes': signedBytes,
      'updatedAt': updatedAt.toJson(),
    };
  }

  static ReceiptInclude include() {
    return ReceiptInclude._();
  }

  static ReceiptIncludeList includeList({
    _is.WhereExpressionBuilder<ReceiptTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReceiptTable>? orderBy,
    _is.OrderByListBuilder<ReceiptTable>? orderByList,
    ReceiptInclude? include,
  }) {
    return ReceiptIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Receipt.t),
      orderByList: orderByList?.call(Receipt.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ReceiptImpl extends Receipt {
  _ReceiptImpl({
    int? id,
    required String msgId,
    required int status,
    required int reason,
    required int seq,
    required String head8,
    required int type,
    required String actorId,
    required String signedBytes,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         msgId: msgId,
         status: status,
         reason: reason,
         seq: seq,
         head8: head8,
         type: type,
         actorId: actorId,
         signedBytes: signedBytes,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Receipt]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Receipt copyWith({
    Object? id = _Undefined,
    String? msgId,
    int? status,
    int? reason,
    int? seq,
    String? head8,
    int? type,
    String? actorId,
    String? signedBytes,
    DateTime? updatedAt,
  }) {
    return Receipt(
      id: id is int? ? id : this.id,
      msgId: msgId ?? this.msgId,
      status: status ?? this.status,
      reason: reason ?? this.reason,
      seq: seq ?? this.seq,
      head8: head8 ?? this.head8,
      type: type ?? this.type,
      actorId: actorId ?? this.actorId,
      signedBytes: signedBytes ?? this.signedBytes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ReceiptUpdateTable extends _is.UpdateTable<ReceiptTable> {
  ReceiptUpdateTable(super.table);

  _is.ColumnValue<String, String> msgId(String value) =>
      _is.ColumnValue(table.msgId, value);

  _is.ColumnValue<int, int> status(int value) =>
      _is.ColumnValue(table.status, value);

  _is.ColumnValue<int, int> reason(int value) =>
      _is.ColumnValue(table.reason, value);

  _is.ColumnValue<int, int> seq(int value) => _is.ColumnValue(table.seq, value);

  _is.ColumnValue<String, String> head8(String value) =>
      _is.ColumnValue(table.head8, value);

  _is.ColumnValue<int, int> type(int value) =>
      _is.ColumnValue(table.type, value);

  _is.ColumnValue<String, String> actorId(String value) =>
      _is.ColumnValue(table.actorId, value);

  _is.ColumnValue<String, String> signedBytes(String value) =>
      _is.ColumnValue(table.signedBytes, value);

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(table.updatedAt, value);
}

class ReceiptTable extends _is.Table<int?> {
  ReceiptTable({super.tableRelation}) : super(tableName: 'receipt') {
    updateTable = ReceiptUpdateTable(this);
    msgId = _is.ColumnString('msgId', this);
    status = _is.ColumnInt('status', this);
    reason = _is.ColumnInt('reason', this);
    seq = _is.ColumnInt('seq', this);
    head8 = _is.ColumnString('head8', this);
    type = _is.ColumnInt('type', this);
    actorId = _is.ColumnString('actorId', this);
    signedBytes = _is.ColumnString('signedBytes', this);
    updatedAt = _is.ColumnDateTime('updatedAt', this, hasDefault: true);
  }

  late final ReceiptUpdateTable updateTable;

  late final _is.ColumnString msgId;

  late final _is.ColumnInt status;

  late final _is.ColumnInt reason;

  late final _is.ColumnInt seq;

  late final _is.ColumnString head8;

  late final _is.ColumnInt type;

  late final _is.ColumnString actorId;

  late final _is.ColumnString signedBytes;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    msgId,
    status,
    reason,
    seq,
    head8,
    type,
    actorId,
    signedBytes,
    updatedAt,
  ];
}

class ReceiptInclude extends _is.IncludeObject {
  ReceiptInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Receipt.t;
}

class ReceiptIncludeList extends _is.IncludeList {
  ReceiptIncludeList._({
    _is.WhereExpressionBuilder<ReceiptTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Receipt.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Receipt.t;
}

class ReceiptRepository {
  const ReceiptRepository._();

  /// Returns a list of [Receipt]s matching the given query parameters.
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
  Future<List<Receipt>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReceiptTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReceiptTable>? orderBy,
    _is.OrderByListBuilder<ReceiptTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Receipt>(
      where: where?.call(Receipt.t),
      orderBy: orderBy?.call(Receipt.t),
      orderByList: orderByList?.call(Receipt.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Receipt]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Receipt.t`.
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
  _ida.Stream<List<Receipt>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReceiptTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReceiptTable>? orderBy,
    _is.OrderByListBuilder<ReceiptTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Receipt>(
      where: where?.call(Receipt.t),
      orderBy: orderBy?.call(Receipt.t),
      orderByList: orderByList?.call(Receipt.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Receipt] matching the given query parameters.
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
  Future<Receipt?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReceiptTable>? where,
    int? offset,
    _is.OrderByBuilder<ReceiptTable>? orderBy,
    _is.OrderByListBuilder<ReceiptTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Receipt>(
      where: where?.call(Receipt.t),
      orderBy: orderBy?.call(Receipt.t),
      orderByList: orderByList?.call(Receipt.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Receipt] by its [id] or null if no such row exists.
  Future<Receipt?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Receipt>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Receipt]s in the list and returns the inserted rows.
  ///
  /// The returned [Receipt]s will have their `id` fields set.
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
  Future<List<Receipt>> insert(
    _is.DatabaseSession session,
    List<Receipt> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Receipt>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Receipt] and returns the inserted row.
  ///
  /// The returned [Receipt] will have its `id` field set.
  Future<Receipt> insertRow(
    _is.DatabaseSession session,
    Receipt row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Receipt>(row, transaction: transaction);
  }

  /// Upserts all [Receipt]s in the list and returns the resulting rows.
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
  /// The returned [Receipt]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Receipt>> upsert(
    _is.DatabaseSession session,
    List<Receipt> rows, {
    required _is.ColumnSelections<ReceiptTable> conflictColumns,
    _is.ColumnSelections<ReceiptTable>? updateColumns,
    _is.WhereExpressionBuilder<ReceiptTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Receipt>(
      rows,
      conflictColumns: conflictColumns(Receipt.t),
      updateColumns: updateColumns?.call(Receipt.t),
      updateWhere: updateWhere?.call(Receipt.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Receipt] and returns the resulting row.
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
  /// The returned [Receipt] will have its `id` field set.
  Future<Receipt?> upsertRow(
    _is.DatabaseSession session,
    Receipt row, {
    required _is.ColumnSelections<ReceiptTable> conflictColumns,
    _is.ColumnSelections<ReceiptTable>? updateColumns,
    _is.WhereExpressionBuilder<ReceiptTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Receipt>(
      row,
      conflictColumns: conflictColumns(Receipt.t),
      updateColumns: updateColumns?.call(Receipt.t),
      updateWhere: updateWhere?.call(Receipt.t),
      transaction: transaction,
    );
  }

  /// Updates all [Receipt]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Receipt>> update(
    _is.DatabaseSession session,
    List<Receipt> rows, {
    _is.ColumnSelections<ReceiptTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Receipt>(
      rows,
      columns: columns?.call(Receipt.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Receipt]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Receipt> updateRow(
    _is.DatabaseSession session,
    Receipt row, {
    _is.ColumnSelections<ReceiptTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Receipt>(
      row,
      columns: columns?.call(Receipt.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Receipt] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Receipt?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ReceiptUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Receipt>(
      id,
      columnValues: columnValues(Receipt.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Receipt]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Receipt>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ReceiptUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ReceiptTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ReceiptTable>? orderBy,
    _is.OrderByListBuilder<ReceiptTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Receipt>(
      columnValues: columnValues(Receipt.t.updateTable),
      where: where(Receipt.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Receipt.t),
      orderByList: orderByList?.call(Receipt.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Receipt]s in the list and returns the deleted rows.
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
  Future<List<Receipt>> delete(
    _is.DatabaseSession session,
    List<Receipt> rows, {
    _is.OrderByBuilder<ReceiptTable>? orderBy,
    _is.OrderByListBuilder<ReceiptTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Receipt>(
      rows,
      orderBy: orderBy?.call(Receipt.t),
      orderByList: orderByList?.call(Receipt.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Receipt].
  Future<Receipt> deleteRow(
    _is.DatabaseSession session,
    Receipt row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Receipt>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Receipt>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ReceiptTable> where,
    _is.OrderByBuilder<ReceiptTable>? orderBy,
    _is.OrderByListBuilder<ReceiptTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Receipt>(
      where: where(Receipt.t),
      orderBy: orderBy?.call(Receipt.t),
      orderByList: orderByList?.call(Receipt.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ReceiptTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Receipt>(
      where: where?.call(Receipt.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Receipt] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ReceiptTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Receipt>(
      where: where(Receipt.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
