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

/// A saved ShakeQuest round score.
abstract class Score implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Score._({
    this.id,
    required this.nickname,
    required this.score,
    required this.createdAt,
  });

  factory Score({
    int? id,
    required String nickname,
    required int score,
    required DateTime createdAt,
  }) = _ScoreImpl;

  factory Score.fromJson(Map<String, dynamic> jsonSerialization) {
    return Score(
      id: jsonSerialization['id'] as int?,
      nickname: jsonSerialization['nickname'] as String,
      score: jsonSerialization['score'] as int,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = ScoreTable();

  static const db = ScoreRepository._();

  @override
  int? id;

  /// Trimmed player nickname (2 to 20 characters).
  String nickname;

  /// Number of counted shakes in a 10-second round.
  int score;

  /// Server timestamp when the score was recorded (UTC).
  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Score]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Score copyWith({
    int? id,
    String? nickname,
    int? score,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Score',
      if (id != null) 'id': id,
      'nickname': nickname,
      'score': score,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Score',
      if (id != null) 'id': id,
      'nickname': nickname,
      'score': score,
      'createdAt': createdAt.toJson(),
    };
  }

  static ScoreInclude include() {
    return ScoreInclude._();
  }

  static ScoreIncludeList includeList({
    _is.WhereExpressionBuilder<ScoreTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ScoreTable>? orderBy,
    _is.OrderByListBuilder<ScoreTable>? orderByList,
    ScoreInclude? include,
  }) {
    return ScoreIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Score.t),
      orderByList: orderByList?.call(Score.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ScoreImpl extends Score {
  _ScoreImpl({
    int? id,
    required String nickname,
    required int score,
    required DateTime createdAt,
  }) : super._(
         id: id,
         nickname: nickname,
         score: score,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Score]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Score copyWith({
    Object? id = _Undefined,
    String? nickname,
    int? score,
    DateTime? createdAt,
  }) {
    return Score(
      id: id is int? ? id : this.id,
      nickname: nickname ?? this.nickname,
      score: score ?? this.score,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class ScoreUpdateTable extends _is.UpdateTable<ScoreTable> {
  ScoreUpdateTable(super.table);

  _is.ColumnValue<String, String> nickname(String value) => _is.ColumnValue(
    table.nickname,
    value,
  );

  _is.ColumnValue<int, int> score(int value) => _is.ColumnValue(
    table.score,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class ScoreTable extends _is.Table<int?> {
  ScoreTable({super.tableRelation}) : super(tableName: 'score') {
    updateTable = ScoreUpdateTable(this);
    nickname = _is.ColumnString(
      'nickname',
      this,
    );
    score = _is.ColumnInt(
      'score',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final ScoreUpdateTable updateTable;

  /// Trimmed player nickname (2 to 20 characters).
  late final _is.ColumnString nickname;

  /// Number of counted shakes in a 10-second round.
  late final _is.ColumnInt score;

  /// Server timestamp when the score was recorded (UTC).
  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    nickname,
    score,
    createdAt,
  ];
}

class ScoreInclude extends _is.IncludeObject {
  ScoreInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Score.t;
}

class ScoreIncludeList extends _is.IncludeList {
  ScoreIncludeList._({
    _is.WhereExpressionBuilder<ScoreTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Score.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Score.t;
}

class ScoreRepository {
  const ScoreRepository._();

  /// Returns a list of [Score]s matching the given query parameters.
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
  Future<List<Score>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ScoreTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ScoreTable>? orderBy,
    _is.OrderByListBuilder<ScoreTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Score>(
      where: where?.call(Score.t),
      orderBy: orderBy?.call(Score.t),
      orderByList: orderByList?.call(Score.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Score]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `Score.t`.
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
  _ida.Stream<List<Score>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ScoreTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ScoreTable>? orderBy,
    _is.OrderByListBuilder<ScoreTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Score>(
      where: where?.call(Score.t),
      orderBy: orderBy?.call(Score.t),
      orderByList: orderByList?.call(Score.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Score] matching the given query parameters.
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
  Future<Score?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ScoreTable>? where,
    int? offset,
    _is.OrderByBuilder<ScoreTable>? orderBy,
    _is.OrderByListBuilder<ScoreTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Score>(
      where: where?.call(Score.t),
      orderBy: orderBy?.call(Score.t),
      orderByList: orderByList?.call(Score.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Score] by its [id] or null if no such row exists.
  Future<Score?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Score>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Score]s in the list and returns the inserted rows.
  ///
  /// The returned [Score]s will have their `id` fields set.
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
  Future<List<Score>> insert(
    _is.DatabaseSession session,
    List<Score> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Score>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Score] and returns the inserted row.
  ///
  /// The returned [Score] will have its `id` field set.
  Future<Score> insertRow(
    _is.DatabaseSession session,
    Score row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Score>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Score]s in the list and returns the resulting rows.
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
  /// The returned [Score]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Score>> upsert(
    _is.DatabaseSession session,
    List<Score> rows, {
    required _is.ColumnSelections<ScoreTable> conflictColumns,
    _is.ColumnSelections<ScoreTable>? updateColumns,
    _is.WhereExpressionBuilder<ScoreTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Score>(
      rows,
      conflictColumns: conflictColumns(Score.t),
      updateColumns: updateColumns?.call(Score.t),
      updateWhere: updateWhere?.call(Score.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Score] and returns the resulting row.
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
  /// The returned [Score] will have its `id` field set.
  Future<Score?> upsertRow(
    _is.DatabaseSession session,
    Score row, {
    required _is.ColumnSelections<ScoreTable> conflictColumns,
    _is.ColumnSelections<ScoreTable>? updateColumns,
    _is.WhereExpressionBuilder<ScoreTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Score>(
      row,
      conflictColumns: conflictColumns(Score.t),
      updateColumns: updateColumns?.call(Score.t),
      updateWhere: updateWhere?.call(Score.t),
      transaction: transaction,
    );
  }

  /// Updates all [Score]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Score>> update(
    _is.DatabaseSession session,
    List<Score> rows, {
    _is.ColumnSelections<ScoreTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Score>(
      rows,
      columns: columns?.call(Score.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Score]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Score> updateRow(
    _is.DatabaseSession session,
    Score row, {
    _is.ColumnSelections<ScoreTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Score>(
      row,
      columns: columns?.call(Score.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Score] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Score?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ScoreUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Score>(
      id,
      columnValues: columnValues(Score.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Score]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Score>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ScoreUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ScoreTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ScoreTable>? orderBy,
    _is.OrderByListBuilder<ScoreTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Score>(
      columnValues: columnValues(Score.t.updateTable),
      where: where(Score.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Score.t),
      orderByList: orderByList?.call(Score.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Score]s in the list and returns the deleted rows.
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
  Future<List<Score>> delete(
    _is.DatabaseSession session,
    List<Score> rows, {
    _is.OrderByBuilder<ScoreTable>? orderBy,
    _is.OrderByListBuilder<ScoreTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Score>(
      rows,
      orderBy: orderBy?.call(Score.t),
      orderByList: orderByList?.call(Score.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Score].
  Future<Score> deleteRow(
    _is.DatabaseSession session,
    Score row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Score>(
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
  Future<List<Score>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ScoreTable> where,
    _is.OrderByBuilder<ScoreTable>? orderBy,
    _is.OrderByListBuilder<ScoreTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Score>(
      where: where(Score.t),
      orderBy: orderBy?.call(Score.t),
      orderByList: orderByList?.call(Score.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ScoreTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Score>(
      where: where?.call(Score.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Score] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ScoreTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Score>(
      where: where(Score.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
