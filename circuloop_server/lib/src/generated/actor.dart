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

abstract class Actor implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Actor._({
    this.id,
    required this.actorId,
    required this.pubkey,
    required this.role,
    String? status,
    DateTime? registeredAt,
  }) : status = status ?? 'active',
       registeredAt = registeredAt ?? DateTime.now();

  factory Actor({
    int? id,
    required String actorId,
    required String pubkey,
    required String role,
    String? status,
    DateTime? registeredAt,
  }) = _ActorImpl;

  factory Actor.fromJson(Map<String, dynamic> jsonSerialization) {
    return Actor(
      id: jsonSerialization['id'] as int?,
      actorId: jsonSerialization['actorId'] as String,
      pubkey: jsonSerialization['pubkey'] as String,
      role: jsonSerialization['role'] as String,
      status: jsonSerialization['status'] as String?,
      registeredAt: jsonSerialization['registeredAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['registeredAt'],
            ),
    );
  }

  static final t = ActorTable();

  static const db = ActorRepository._();

  @override
  int? id;

  String actorId;

  String pubkey;

  String role;

  String status;

  DateTime registeredAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Actor]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Actor copyWith({
    int? id,
    String? actorId,
    String? pubkey,
    String? role,
    String? status,
    DateTime? registeredAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Actor',
      if (id != null) 'id': id,
      'actorId': actorId,
      'pubkey': pubkey,
      'role': role,
      'status': status,
      'registeredAt': registeredAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Actor',
      if (id != null) 'id': id,
      'actorId': actorId,
      'pubkey': pubkey,
      'role': role,
      'status': status,
      'registeredAt': registeredAt.toJson(),
    };
  }

  static ActorInclude include() {
    return ActorInclude._();
  }

  static ActorIncludeList includeList({
    _is.WhereExpressionBuilder<ActorTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ActorTable>? orderBy,
    _is.OrderByListBuilder<ActorTable>? orderByList,
    ActorInclude? include,
  }) {
    return ActorIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Actor.t),
      orderByList: orderByList?.call(Actor.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ActorImpl extends Actor {
  _ActorImpl({
    int? id,
    required String actorId,
    required String pubkey,
    required String role,
    String? status,
    DateTime? registeredAt,
  }) : super._(
         id: id,
         actorId: actorId,
         pubkey: pubkey,
         role: role,
         status: status,
         registeredAt: registeredAt,
       );

  /// Returns a shallow copy of this [Actor]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Actor copyWith({
    Object? id = _Undefined,
    String? actorId,
    String? pubkey,
    String? role,
    String? status,
    DateTime? registeredAt,
  }) {
    return Actor(
      id: id is int? ? id : this.id,
      actorId: actorId ?? this.actorId,
      pubkey: pubkey ?? this.pubkey,
      role: role ?? this.role,
      status: status ?? this.status,
      registeredAt: registeredAt ?? this.registeredAt,
    );
  }
}

class ActorUpdateTable extends _is.UpdateTable<ActorTable> {
  ActorUpdateTable(super.table);

  _is.ColumnValue<String, String> actorId(String value) =>
      _is.ColumnValue(table.actorId, value);

  _is.ColumnValue<String, String> pubkey(String value) =>
      _is.ColumnValue(table.pubkey, value);

  _is.ColumnValue<String, String> role(String value) =>
      _is.ColumnValue(table.role, value);

  _is.ColumnValue<String, String> status(String value) =>
      _is.ColumnValue(table.status, value);

  _is.ColumnValue<DateTime, DateTime> registeredAt(DateTime value) =>
      _is.ColumnValue(table.registeredAt, value);
}

class ActorTable extends _is.Table<int?> {
  ActorTable({super.tableRelation}) : super(tableName: 'actor') {
    updateTable = ActorUpdateTable(this);
    actorId = _is.ColumnString('actorId', this);
    pubkey = _is.ColumnString('pubkey', this);
    role = _is.ColumnString('role', this);
    status = _is.ColumnString('status', this, hasDefault: true);
    registeredAt = _is.ColumnDateTime('registeredAt', this, hasDefault: true);
  }

  late final ActorUpdateTable updateTable;

  late final _is.ColumnString actorId;

  late final _is.ColumnString pubkey;

  late final _is.ColumnString role;

  late final _is.ColumnString status;

  late final _is.ColumnDateTime registeredAt;

  @override
  List<_is.Column> get columns => [
    id,
    actorId,
    pubkey,
    role,
    status,
    registeredAt,
  ];
}

class ActorInclude extends _is.IncludeObject {
  ActorInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Actor.t;
}

class ActorIncludeList extends _is.IncludeList {
  ActorIncludeList._({
    _is.WhereExpressionBuilder<ActorTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Actor.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Actor.t;
}

class ActorRepository {
  const ActorRepository._();

  /// Returns a list of [Actor]s matching the given query parameters.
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
  Future<List<Actor>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ActorTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ActorTable>? orderBy,
    _is.OrderByListBuilder<ActorTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Actor>(
      where: where?.call(Actor.t),
      orderBy: orderBy?.call(Actor.t),
      orderByList: orderByList?.call(Actor.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Actor]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Actor.t`.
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
  _ida.Stream<List<Actor>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ActorTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ActorTable>? orderBy,
    _is.OrderByListBuilder<ActorTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Actor>(
      where: where?.call(Actor.t),
      orderBy: orderBy?.call(Actor.t),
      orderByList: orderByList?.call(Actor.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Actor] matching the given query parameters.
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
  Future<Actor?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ActorTable>? where,
    int? offset,
    _is.OrderByBuilder<ActorTable>? orderBy,
    _is.OrderByListBuilder<ActorTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Actor>(
      where: where?.call(Actor.t),
      orderBy: orderBy?.call(Actor.t),
      orderByList: orderByList?.call(Actor.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Actor] by its [id] or null if no such row exists.
  Future<Actor?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Actor>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Actor]s in the list and returns the inserted rows.
  ///
  /// The returned [Actor]s will have their `id` fields set.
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
  Future<List<Actor>> insert(
    _is.DatabaseSession session,
    List<Actor> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Actor>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Actor] and returns the inserted row.
  ///
  /// The returned [Actor] will have its `id` field set.
  Future<Actor> insertRow(
    _is.DatabaseSession session,
    Actor row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Actor>(row, transaction: transaction);
  }

  /// Upserts all [Actor]s in the list and returns the resulting rows.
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
  /// The returned [Actor]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Actor>> upsert(
    _is.DatabaseSession session,
    List<Actor> rows, {
    required _is.ColumnSelections<ActorTable> conflictColumns,
    _is.ColumnSelections<ActorTable>? updateColumns,
    _is.WhereExpressionBuilder<ActorTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Actor>(
      rows,
      conflictColumns: conflictColumns(Actor.t),
      updateColumns: updateColumns?.call(Actor.t),
      updateWhere: updateWhere?.call(Actor.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Actor] and returns the resulting row.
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
  /// The returned [Actor] will have its `id` field set.
  Future<Actor?> upsertRow(
    _is.DatabaseSession session,
    Actor row, {
    required _is.ColumnSelections<ActorTable> conflictColumns,
    _is.ColumnSelections<ActorTable>? updateColumns,
    _is.WhereExpressionBuilder<ActorTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Actor>(
      row,
      conflictColumns: conflictColumns(Actor.t),
      updateColumns: updateColumns?.call(Actor.t),
      updateWhere: updateWhere?.call(Actor.t),
      transaction: transaction,
    );
  }

  /// Updates all [Actor]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Actor>> update(
    _is.DatabaseSession session,
    List<Actor> rows, {
    _is.ColumnSelections<ActorTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Actor>(
      rows,
      columns: columns?.call(Actor.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Actor]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Actor> updateRow(
    _is.DatabaseSession session,
    Actor row, {
    _is.ColumnSelections<ActorTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Actor>(
      row,
      columns: columns?.call(Actor.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Actor] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Actor?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ActorUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Actor>(
      id,
      columnValues: columnValues(Actor.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Actor]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Actor>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ActorUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ActorTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ActorTable>? orderBy,
    _is.OrderByListBuilder<ActorTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Actor>(
      columnValues: columnValues(Actor.t.updateTable),
      where: where(Actor.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Actor.t),
      orderByList: orderByList?.call(Actor.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Actor]s in the list and returns the deleted rows.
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
  Future<List<Actor>> delete(
    _is.DatabaseSession session,
    List<Actor> rows, {
    _is.OrderByBuilder<ActorTable>? orderBy,
    _is.OrderByListBuilder<ActorTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Actor>(
      rows,
      orderBy: orderBy?.call(Actor.t),
      orderByList: orderByList?.call(Actor.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Actor].
  Future<Actor> deleteRow(
    _is.DatabaseSession session,
    Actor row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Actor>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Actor>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ActorTable> where,
    _is.OrderByBuilder<ActorTable>? orderBy,
    _is.OrderByListBuilder<ActorTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Actor>(
      where: where(Actor.t),
      orderBy: orderBy?.call(Actor.t),
      orderByList: orderByList?.call(Actor.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ActorTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Actor>(
      where: where?.call(Actor.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Actor] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ActorTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Actor>(
      where: where(Actor.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
