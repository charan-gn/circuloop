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

abstract class Lot implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Lot._({
    this.id,
    required this.lotId,
    required this.material,
    required this.condition,
    required this.grade,
    required this.contaminationBps,
    required this.weightG,
    required this.ownerId,
    required this.status,
    this.pendingReceiverId,
    this.pendingSenderId,
    required this.originMsgId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Lot({
    int? id,
    required String lotId,
    required int material,
    required int condition,
    required int grade,
    required int contaminationBps,
    required int weightG,
    required String ownerId,
    required String status,
    String? pendingReceiverId,
    String? pendingSenderId,
    required String originMsgId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _LotImpl;

  factory Lot.fromJson(Map<String, dynamic> jsonSerialization) {
    return Lot(
      id: jsonSerialization['id'] as int?,
      lotId: jsonSerialization['lotId'] as String,
      material: jsonSerialization['material'] as int,
      condition: jsonSerialization['condition'] as int,
      grade: jsonSerialization['grade'] as int,
      contaminationBps: jsonSerialization['contaminationBps'] as int,
      weightG: jsonSerialization['weightG'] as int,
      ownerId: jsonSerialization['ownerId'] as String,
      status: jsonSerialization['status'] as String,
      pendingReceiverId: jsonSerialization['pendingReceiverId'] as String?,
      pendingSenderId: jsonSerialization['pendingSenderId'] as String?,
      originMsgId: jsonSerialization['originMsgId'] as String,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  static final t = LotTable();

  static const db = LotRepository._();

  @override
  int? id;

  String lotId;

  int material;

  int condition;

  int grade;

  int contaminationBps;

  int weightG;

  String ownerId;

  String status;

  String? pendingReceiverId;

  String? pendingSenderId;

  String originMsgId;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Lot]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Lot copyWith({
    int? id,
    String? lotId,
    int? material,
    int? condition,
    int? grade,
    int? contaminationBps,
    int? weightG,
    String? ownerId,
    String? status,
    String? pendingReceiverId,
    String? pendingSenderId,
    String? originMsgId,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Lot',
      if (id != null) 'id': id,
      'lotId': lotId,
      'material': material,
      'condition': condition,
      'grade': grade,
      'contaminationBps': contaminationBps,
      'weightG': weightG,
      'ownerId': ownerId,
      'status': status,
      if (pendingReceiverId != null) 'pendingReceiverId': pendingReceiverId,
      if (pendingSenderId != null) 'pendingSenderId': pendingSenderId,
      'originMsgId': originMsgId,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Lot',
      if (id != null) 'id': id,
      'lotId': lotId,
      'material': material,
      'condition': condition,
      'grade': grade,
      'contaminationBps': contaminationBps,
      'weightG': weightG,
      'ownerId': ownerId,
      'status': status,
      if (pendingReceiverId != null) 'pendingReceiverId': pendingReceiverId,
      if (pendingSenderId != null) 'pendingSenderId': pendingSenderId,
      'originMsgId': originMsgId,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static LotInclude include() {
    return LotInclude._();
  }

  static LotIncludeList includeList({
    _is.WhereExpressionBuilder<LotTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LotTable>? orderBy,
    _is.OrderByListBuilder<LotTable>? orderByList,
    LotInclude? include,
  }) {
    return LotIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Lot.t),
      orderByList: orderByList?.call(Lot.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LotImpl extends Lot {
  _LotImpl({
    int? id,
    required String lotId,
    required int material,
    required int condition,
    required int grade,
    required int contaminationBps,
    required int weightG,
    required String ownerId,
    required String status,
    String? pendingReceiverId,
    String? pendingSenderId,
    required String originMsgId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         lotId: lotId,
         material: material,
         condition: condition,
         grade: grade,
         contaminationBps: contaminationBps,
         weightG: weightG,
         ownerId: ownerId,
         status: status,
         pendingReceiverId: pendingReceiverId,
         pendingSenderId: pendingSenderId,
         originMsgId: originMsgId,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Lot]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Lot copyWith({
    Object? id = _Undefined,
    String? lotId,
    int? material,
    int? condition,
    int? grade,
    int? contaminationBps,
    int? weightG,
    String? ownerId,
    String? status,
    Object? pendingReceiverId = _Undefined,
    Object? pendingSenderId = _Undefined,
    String? originMsgId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Lot(
      id: id is int? ? id : this.id,
      lotId: lotId ?? this.lotId,
      material: material ?? this.material,
      condition: condition ?? this.condition,
      grade: grade ?? this.grade,
      contaminationBps: contaminationBps ?? this.contaminationBps,
      weightG: weightG ?? this.weightG,
      ownerId: ownerId ?? this.ownerId,
      status: status ?? this.status,
      pendingReceiverId: pendingReceiverId is String?
          ? pendingReceiverId
          : this.pendingReceiverId,
      pendingSenderId: pendingSenderId is String?
          ? pendingSenderId
          : this.pendingSenderId,
      originMsgId: originMsgId ?? this.originMsgId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class LotUpdateTable extends _is.UpdateTable<LotTable> {
  LotUpdateTable(super.table);

  _is.ColumnValue<String, String> lotId(String value) =>
      _is.ColumnValue(table.lotId, value);

  _is.ColumnValue<int, int> material(int value) =>
      _is.ColumnValue(table.material, value);

  _is.ColumnValue<int, int> condition(int value) =>
      _is.ColumnValue(table.condition, value);

  _is.ColumnValue<int, int> grade(int value) =>
      _is.ColumnValue(table.grade, value);

  _is.ColumnValue<int, int> contaminationBps(int value) =>
      _is.ColumnValue(table.contaminationBps, value);

  _is.ColumnValue<int, int> weightG(int value) =>
      _is.ColumnValue(table.weightG, value);

  _is.ColumnValue<String, String> ownerId(String value) =>
      _is.ColumnValue(table.ownerId, value);

  _is.ColumnValue<String, String> status(String value) =>
      _is.ColumnValue(table.status, value);

  _is.ColumnValue<String, String> pendingReceiverId(String? value) =>
      _is.ColumnValue(table.pendingReceiverId, value);

  _is.ColumnValue<String, String> pendingSenderId(String? value) =>
      _is.ColumnValue(table.pendingSenderId, value);

  _is.ColumnValue<String, String> originMsgId(String value) =>
      _is.ColumnValue(table.originMsgId, value);

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(table.createdAt, value);

  _is.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _is.ColumnValue(table.updatedAt, value);
}

class LotTable extends _is.Table<int?> {
  LotTable({super.tableRelation}) : super(tableName: 'lot') {
    updateTable = LotUpdateTable(this);
    lotId = _is.ColumnString('lotId', this);
    material = _is.ColumnInt('material', this);
    condition = _is.ColumnInt('condition', this);
    grade = _is.ColumnInt('grade', this);
    contaminationBps = _is.ColumnInt('contaminationBps', this);
    weightG = _is.ColumnInt('weightG', this);
    ownerId = _is.ColumnString('ownerId', this);
    status = _is.ColumnString('status', this);
    pendingReceiverId = _is.ColumnString('pendingReceiverId', this);
    pendingSenderId = _is.ColumnString('pendingSenderId', this);
    originMsgId = _is.ColumnString('originMsgId', this);
    createdAt = _is.ColumnDateTime('createdAt', this, hasDefault: true);
    updatedAt = _is.ColumnDateTime('updatedAt', this, hasDefault: true);
  }

  late final LotUpdateTable updateTable;

  late final _is.ColumnString lotId;

  late final _is.ColumnInt material;

  late final _is.ColumnInt condition;

  late final _is.ColumnInt grade;

  late final _is.ColumnInt contaminationBps;

  late final _is.ColumnInt weightG;

  late final _is.ColumnString ownerId;

  late final _is.ColumnString status;

  late final _is.ColumnString pendingReceiverId;

  late final _is.ColumnString pendingSenderId;

  late final _is.ColumnString originMsgId;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnDateTime updatedAt;

  @override
  List<_is.Column> get columns => [
    id,
    lotId,
    material,
    condition,
    grade,
    contaminationBps,
    weightG,
    ownerId,
    status,
    pendingReceiverId,
    pendingSenderId,
    originMsgId,
    createdAt,
    updatedAt,
  ];
}

class LotInclude extends _is.IncludeObject {
  LotInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Lot.t;
}

class LotIncludeList extends _is.IncludeList {
  LotIncludeList._({
    _is.WhereExpressionBuilder<LotTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Lot.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Lot.t;
}

class LotRepository {
  const LotRepository._();

  /// Returns a list of [Lot]s matching the given query parameters.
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
  Future<List<Lot>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LotTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LotTable>? orderBy,
    _is.OrderByListBuilder<LotTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Lot>(
      where: where?.call(Lot.t),
      orderBy: orderBy?.call(Lot.t),
      orderByList: orderByList?.call(Lot.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Lot]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Lot.t`.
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
  _ida.Stream<List<Lot>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LotTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LotTable>? orderBy,
    _is.OrderByListBuilder<LotTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Lot>(
      where: where?.call(Lot.t),
      orderBy: orderBy?.call(Lot.t),
      orderByList: orderByList?.call(Lot.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Lot] matching the given query parameters.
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
  Future<Lot?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LotTable>? where,
    int? offset,
    _is.OrderByBuilder<LotTable>? orderBy,
    _is.OrderByListBuilder<LotTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Lot>(
      where: where?.call(Lot.t),
      orderBy: orderBy?.call(Lot.t),
      orderByList: orderByList?.call(Lot.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Lot] by its [id] or null if no such row exists.
  Future<Lot?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Lot>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Lot]s in the list and returns the inserted rows.
  ///
  /// The returned [Lot]s will have their `id` fields set.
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
  Future<List<Lot>> insert(
    _is.DatabaseSession session,
    List<Lot> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Lot>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Lot] and returns the inserted row.
  ///
  /// The returned [Lot] will have its `id` field set.
  Future<Lot> insertRow(
    _is.DatabaseSession session,
    Lot row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Lot>(row, transaction: transaction);
  }

  /// Upserts all [Lot]s in the list and returns the resulting rows.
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
  /// The returned [Lot]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Lot>> upsert(
    _is.DatabaseSession session,
    List<Lot> rows, {
    required _is.ColumnSelections<LotTable> conflictColumns,
    _is.ColumnSelections<LotTable>? updateColumns,
    _is.WhereExpressionBuilder<LotTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Lot>(
      rows,
      conflictColumns: conflictColumns(Lot.t),
      updateColumns: updateColumns?.call(Lot.t),
      updateWhere: updateWhere?.call(Lot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Lot] and returns the resulting row.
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
  /// The returned [Lot] will have its `id` field set.
  Future<Lot?> upsertRow(
    _is.DatabaseSession session,
    Lot row, {
    required _is.ColumnSelections<LotTable> conflictColumns,
    _is.ColumnSelections<LotTable>? updateColumns,
    _is.WhereExpressionBuilder<LotTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Lot>(
      row,
      conflictColumns: conflictColumns(Lot.t),
      updateColumns: updateColumns?.call(Lot.t),
      updateWhere: updateWhere?.call(Lot.t),
      transaction: transaction,
    );
  }

  /// Updates all [Lot]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Lot>> update(
    _is.DatabaseSession session,
    List<Lot> rows, {
    _is.ColumnSelections<LotTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Lot>(
      rows,
      columns: columns?.call(Lot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Lot]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Lot> updateRow(
    _is.DatabaseSession session,
    Lot row, {
    _is.ColumnSelections<LotTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Lot>(
      row,
      columns: columns?.call(Lot.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Lot] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Lot?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<LotUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Lot>(
      id,
      columnValues: columnValues(Lot.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Lot]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Lot>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<LotUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<LotTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LotTable>? orderBy,
    _is.OrderByListBuilder<LotTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Lot>(
      columnValues: columnValues(Lot.t.updateTable),
      where: where(Lot.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Lot.t),
      orderByList: orderByList?.call(Lot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Lot]s in the list and returns the deleted rows.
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
  Future<List<Lot>> delete(
    _is.DatabaseSession session,
    List<Lot> rows, {
    _is.OrderByBuilder<LotTable>? orderBy,
    _is.OrderByListBuilder<LotTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Lot>(
      rows,
      orderBy: orderBy?.call(Lot.t),
      orderByList: orderByList?.call(Lot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Lot].
  Future<Lot> deleteRow(
    _is.DatabaseSession session,
    Lot row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Lot>(row, transaction: transaction);
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Lot>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<LotTable> where,
    _is.OrderByBuilder<LotTable>? orderBy,
    _is.OrderByListBuilder<LotTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Lot>(
      where: where(Lot.t),
      orderBy: orderBy?.call(Lot.t),
      orderByList: orderByList?.call(Lot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LotTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Lot>(
      where: where?.call(Lot.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Lot] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<LotTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Lot>(
      where: where(Lot.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
