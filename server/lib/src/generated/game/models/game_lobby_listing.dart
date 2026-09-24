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

import 'package:serverpod/serverpod.dart' as _i1;

abstract class GameLobbyListing
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  GameLobbyListing._({
    this.id,
    required this.matchId,
    required this.visibility,
    required this.name,
    this.inviteCode,
  });

  factory GameLobbyListing({
    int? id,
    required int matchId,
    required String visibility,
    required String name,
    String? inviteCode,
  }) = _GameLobbyListingImpl;

  factory GameLobbyListing.fromJson(Map<String, dynamic> jsonSerialization) {
    return GameLobbyListing(
      id: jsonSerialization['id'] as int?,
      matchId: jsonSerialization['matchId'] as int,
      visibility: jsonSerialization['visibility'] as String,
      name: jsonSerialization['name'] as String,
      inviteCode: jsonSerialization['inviteCode'] as String?,
    );
  }

  static final t = GameLobbyListingTable();

  static const db = GameLobbyListingRepository._();

  @override
  int? id;

  int matchId;

  String visibility;

  String name;

  String? inviteCode;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [GameLobbyListing]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GameLobbyListing copyWith({
    int? id,
    int? matchId,
    String? visibility,
    String? name,
    String? inviteCode,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GameLobbyListing',
      if (id != null) 'id': id,
      'matchId': matchId,
      'visibility': visibility,
      'name': name,
      if (inviteCode != null) 'inviteCode': inviteCode,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static GameLobbyListingInclude include() {
    return GameLobbyListingInclude._();
  }

  static GameLobbyListingIncludeList includeList({
    _i1.WhereExpressionBuilder<GameLobbyListingTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<GameLobbyListingTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<GameLobbyListingTable>? orderByList,
    GameLobbyListingInclude? include,
  }) {
    return GameLobbyListingIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GameLobbyListing.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(GameLobbyListing.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GameLobbyListingImpl extends GameLobbyListing {
  _GameLobbyListingImpl({
    int? id,
    required int matchId,
    required String visibility,
    required String name,
    String? inviteCode,
  }) : super._(
         id: id,
         matchId: matchId,
         visibility: visibility,
         name: name,
         inviteCode: inviteCode,
       );

  /// Returns a shallow copy of this [GameLobbyListing]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GameLobbyListing copyWith({
    Object? id = _Undefined,
    int? matchId,
    String? visibility,
    String? name,
    Object? inviteCode = _Undefined,
  }) {
    return GameLobbyListing(
      id: id is int? ? id : this.id,
      matchId: matchId ?? this.matchId,
      visibility: visibility ?? this.visibility,
      name: name ?? this.name,
      inviteCode: inviteCode is String? ? inviteCode : this.inviteCode,
    );
  }
}

class GameLobbyListingUpdateTable
    extends _i1.UpdateTable<GameLobbyListingTable> {
  GameLobbyListingUpdateTable(super.table);

  _i1.ColumnValue<int, int> matchId(int value) => _i1.ColumnValue(
    table.matchId,
    value,
  );

  _i1.ColumnValue<String, String> visibility(String value) => _i1.ColumnValue(
    table.visibility,
    value,
  );

  _i1.ColumnValue<String, String> name(String value) => _i1.ColumnValue(
    table.name,
    value,
  );

  _i1.ColumnValue<String, String> inviteCode(String? value) => _i1.ColumnValue(
    table.inviteCode,
    value,
  );
}

class GameLobbyListingTable extends _i1.Table<int?> {
  GameLobbyListingTable({super.tableRelation})
    : super(tableName: 'aonw_game_lobby_listing') {
    updateTable = GameLobbyListingUpdateTable(this);
    matchId = _i1.ColumnInt(
      'matchId',
      this,
    );
    visibility = _i1.ColumnString(
      'visibility',
      this,
    );
    name = _i1.ColumnString(
      'name',
      this,
    );
    inviteCode = _i1.ColumnString(
      'inviteCode',
      this,
    );
  }

  late final GameLobbyListingUpdateTable updateTable;

  late final _i1.ColumnInt matchId;

  late final _i1.ColumnString visibility;

  late final _i1.ColumnString name;

  late final _i1.ColumnString inviteCode;

  @override
  List<_i1.Column> get columns => [
    id,
    matchId,
    visibility,
    name,
    inviteCode,
  ];
}

class GameLobbyListingInclude extends _i1.IncludeObject {
  GameLobbyListingInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => GameLobbyListing.t;
}

class GameLobbyListingIncludeList extends _i1.IncludeList {
  GameLobbyListingIncludeList._({
    _i1.WhereExpressionBuilder<GameLobbyListingTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(GameLobbyListing.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => GameLobbyListing.t;
}

class GameLobbyListingRepository {
  const GameLobbyListingRepository._();

  /// Returns a list of [GameLobbyListing]s matching the given query parameters.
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
  Future<List<GameLobbyListing>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<GameLobbyListingTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<GameLobbyListingTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<GameLobbyListingTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<GameLobbyListing>(
      where: where?.call(GameLobbyListing.t),
      orderBy: orderBy?.call(GameLobbyListing.t),
      orderByList: orderByList?.call(GameLobbyListing.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [GameLobbyListing] matching the given query parameters.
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
  Future<GameLobbyListing?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<GameLobbyListingTable>? where,
    int? offset,
    _i1.OrderByBuilder<GameLobbyListingTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<GameLobbyListingTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<GameLobbyListing>(
      where: where?.call(GameLobbyListing.t),
      orderBy: orderBy?.call(GameLobbyListing.t),
      orderByList: orderByList?.call(GameLobbyListing.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [GameLobbyListing] by its [id] or null if no such row exists.
  Future<GameLobbyListing?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<GameLobbyListing>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [GameLobbyListing]s in the list and returns the inserted rows.
  ///
  /// The returned [GameLobbyListing]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<GameLobbyListing>> insert(
    _i1.DatabaseSession session,
    List<GameLobbyListing> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<GameLobbyListing>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [GameLobbyListing] and returns the inserted row.
  ///
  /// The returned [GameLobbyListing] will have its `id` field set.
  Future<GameLobbyListing> insertRow(
    _i1.DatabaseSession session,
    GameLobbyListing row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<GameLobbyListing>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [GameLobbyListing]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<GameLobbyListing>> update(
    _i1.DatabaseSession session,
    List<GameLobbyListing> rows, {
    _i1.ColumnSelections<GameLobbyListingTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<GameLobbyListing>(
      rows,
      columns: columns?.call(GameLobbyListing.t),
      transaction: transaction,
    );
  }

  /// Updates a single [GameLobbyListing]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<GameLobbyListing> updateRow(
    _i1.DatabaseSession session,
    GameLobbyListing row, {
    _i1.ColumnSelections<GameLobbyListingTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<GameLobbyListing>(
      row,
      columns: columns?.call(GameLobbyListing.t),
      transaction: transaction,
    );
  }

  /// Updates a single [GameLobbyListing] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<GameLobbyListing?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<GameLobbyListingUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<GameLobbyListing>(
      id,
      columnValues: columnValues(GameLobbyListing.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [GameLobbyListing]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<GameLobbyListing>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<GameLobbyListingUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<GameLobbyListingTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<GameLobbyListingTable>? orderBy,
    _i1.OrderByListBuilder<GameLobbyListingTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<GameLobbyListing>(
      columnValues: columnValues(GameLobbyListing.t.updateTable),
      where: where(GameLobbyListing.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GameLobbyListing.t),
      orderByList: orderByList?.call(GameLobbyListing.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [GameLobbyListing]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<GameLobbyListing>> delete(
    _i1.DatabaseSession session,
    List<GameLobbyListing> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<GameLobbyListing>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [GameLobbyListing].
  Future<GameLobbyListing> deleteRow(
    _i1.DatabaseSession session,
    GameLobbyListing row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<GameLobbyListing>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<GameLobbyListing>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<GameLobbyListingTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<GameLobbyListing>(
      where: where(GameLobbyListing.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<GameLobbyListingTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<GameLobbyListing>(
      where: where?.call(GameLobbyListing.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [GameLobbyListing] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<GameLobbyListingTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<GameLobbyListing>(
      where: where(GameLobbyListing.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
