// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $QueuedLessonsTable extends QueuedLessons
    with TableInfo<$QueuedLessonsTable, QueuedLessonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QueuedLessonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<int> lessonId = GeneratedColumn<int>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _queuedAtMeta = const VerificationMeta(
    'queuedAt',
  );
  @override
  late final GeneratedColumn<DateTime> queuedAt = GeneratedColumn<DateTime>(
    'queued_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    lessonId,
    groupId,
    body,
    queuedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'queued_lessons';
  @override
  VerificationContext validateIntegrity(
    Insertable<QueuedLessonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('queued_at')) {
      context.handle(
        _queuedAtMeta,
        queuedAt.isAcceptableOrUnknown(data['queued_at']!, _queuedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_queuedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, lessonId};
  @override
  QueuedLessonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QueuedLessonRow(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      queuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}queued_at'],
      )!,
    );
  }

  @override
  $QueuedLessonsTable createAlias(String alias) {
    return $QueuedLessonsTable(attachedDatabase, alias);
  }
}

class QueuedLessonRow extends DataClass implements Insertable<QueuedLessonRow> {
  final String userId;
  final int lessonId;
  final int groupId;
  final String body;
  final DateTime queuedAt;
  const QueuedLessonRow({
    required this.userId,
    required this.lessonId,
    required this.groupId,
    required this.body,
    required this.queuedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['lesson_id'] = Variable<int>(lessonId);
    map['group_id'] = Variable<int>(groupId);
    map['body'] = Variable<String>(body);
    map['queued_at'] = Variable<DateTime>(queuedAt);
    return map;
  }

  QueuedLessonsCompanion toCompanion(bool nullToAbsent) {
    return QueuedLessonsCompanion(
      userId: Value(userId),
      lessonId: Value(lessonId),
      groupId: Value(groupId),
      body: Value(body),
      queuedAt: Value(queuedAt),
    );
  }

  factory QueuedLessonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QueuedLessonRow(
      userId: serializer.fromJson<String>(json['userId']),
      lessonId: serializer.fromJson<int>(json['lessonId']),
      groupId: serializer.fromJson<int>(json['groupId']),
      body: serializer.fromJson<String>(json['body']),
      queuedAt: serializer.fromJson<DateTime>(json['queuedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'lessonId': serializer.toJson<int>(lessonId),
      'groupId': serializer.toJson<int>(groupId),
      'body': serializer.toJson<String>(body),
      'queuedAt': serializer.toJson<DateTime>(queuedAt),
    };
  }

  QueuedLessonRow copyWith({
    String? userId,
    int? lessonId,
    int? groupId,
    String? body,
    DateTime? queuedAt,
  }) => QueuedLessonRow(
    userId: userId ?? this.userId,
    lessonId: lessonId ?? this.lessonId,
    groupId: groupId ?? this.groupId,
    body: body ?? this.body,
    queuedAt: queuedAt ?? this.queuedAt,
  );
  QueuedLessonRow copyWithCompanion(QueuedLessonsCompanion data) {
    return QueuedLessonRow(
      userId: data.userId.present ? data.userId.value : this.userId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      body: data.body.present ? data.body.value : this.body,
      queuedAt: data.queuedAt.present ? data.queuedAt.value : this.queuedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QueuedLessonRow(')
          ..write('userId: $userId, ')
          ..write('lessonId: $lessonId, ')
          ..write('groupId: $groupId, ')
          ..write('body: $body, ')
          ..write('queuedAt: $queuedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, lessonId, groupId, body, queuedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QueuedLessonRow &&
          other.userId == this.userId &&
          other.lessonId == this.lessonId &&
          other.groupId == this.groupId &&
          other.body == this.body &&
          other.queuedAt == this.queuedAt);
}

class QueuedLessonsCompanion extends UpdateCompanion<QueuedLessonRow> {
  final Value<String> userId;
  final Value<int> lessonId;
  final Value<int> groupId;
  final Value<String> body;
  final Value<DateTime> queuedAt;
  final Value<int> rowid;
  const QueuedLessonsCompanion({
    this.userId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.body = const Value.absent(),
    this.queuedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QueuedLessonsCompanion.insert({
    required String userId,
    required int lessonId,
    required int groupId,
    required String body,
    required DateTime queuedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       lessonId = Value(lessonId),
       groupId = Value(groupId),
       body = Value(body),
       queuedAt = Value(queuedAt);
  static Insertable<QueuedLessonRow> custom({
    Expression<String>? userId,
    Expression<int>? lessonId,
    Expression<int>? groupId,
    Expression<String>? body,
    Expression<DateTime>? queuedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (groupId != null) 'group_id': groupId,
      if (body != null) 'body': body,
      if (queuedAt != null) 'queued_at': queuedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QueuedLessonsCompanion copyWith({
    Value<String>? userId,
    Value<int>? lessonId,
    Value<int>? groupId,
    Value<String>? body,
    Value<DateTime>? queuedAt,
    Value<int>? rowid,
  }) {
    return QueuedLessonsCompanion(
      userId: userId ?? this.userId,
      lessonId: lessonId ?? this.lessonId,
      groupId: groupId ?? this.groupId,
      body: body ?? this.body,
      queuedAt: queuedAt ?? this.queuedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<int>(lessonId.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (queuedAt.present) {
      map['queued_at'] = Variable<DateTime>(queuedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QueuedLessonsCompanion(')
          ..write('userId: $userId, ')
          ..write('lessonId: $lessonId, ')
          ..write('groupId: $groupId, ')
          ..write('body: $body, ')
          ..write('queuedAt: $queuedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $QueuedLessonsTable queuedLessons = $QueuedLessonsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [queuedLessons];
}

typedef $$QueuedLessonsTableCreateCompanionBuilder =
    QueuedLessonsCompanion Function({
      required String userId,
      required int lessonId,
      required int groupId,
      required String body,
      required DateTime queuedAt,
      Value<int> rowid,
    });
typedef $$QueuedLessonsTableUpdateCompanionBuilder =
    QueuedLessonsCompanion Function({
      Value<String> userId,
      Value<int> lessonId,
      Value<int> groupId,
      Value<String> body,
      Value<DateTime> queuedAt,
      Value<int> rowid,
    });

class $$QueuedLessonsTableFilterComposer
    extends Composer<_$AppDatabase, $QueuedLessonsTable> {
  $$QueuedLessonsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QueuedLessonsTableOrderingComposer
    extends Composer<_$AppDatabase, $QueuedLessonsTable> {
  $$QueuedLessonsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QueuedLessonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QueuedLessonsTable> {
  $$QueuedLessonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<int> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get queuedAt =>
      $composableBuilder(column: $table.queuedAt, builder: (column) => column);
}

class $$QueuedLessonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QueuedLessonsTable,
          QueuedLessonRow,
          $$QueuedLessonsTableFilterComposer,
          $$QueuedLessonsTableOrderingComposer,
          $$QueuedLessonsTableAnnotationComposer,
          $$QueuedLessonsTableCreateCompanionBuilder,
          $$QueuedLessonsTableUpdateCompanionBuilder,
          (
            QueuedLessonRow,
            BaseReferences<_$AppDatabase, $QueuedLessonsTable, QueuedLessonRow>,
          ),
          QueuedLessonRow,
          PrefetchHooks Function()
        > {
  $$QueuedLessonsTableTableManager(_$AppDatabase db, $QueuedLessonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QueuedLessonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QueuedLessonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QueuedLessonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<int> lessonId = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> queuedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QueuedLessonsCompanion(
                userId: userId,
                lessonId: lessonId,
                groupId: groupId,
                body: body,
                queuedAt: queuedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required int lessonId,
                required int groupId,
                required String body,
                required DateTime queuedAt,
                Value<int> rowid = const Value.absent(),
              }) => QueuedLessonsCompanion.insert(
                userId: userId,
                lessonId: lessonId,
                groupId: groupId,
                body: body,
                queuedAt: queuedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QueuedLessonsTable, QueuedLessonRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $QueuedLessonsTable,
                    QueuedLessonRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QueuedLessonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QueuedLessonsTable,
      QueuedLessonRow,
      $$QueuedLessonsTableFilterComposer,
      $$QueuedLessonsTableOrderingComposer,
      $$QueuedLessonsTableAnnotationComposer,
      $$QueuedLessonsTableCreateCompanionBuilder,
      $$QueuedLessonsTableUpdateCompanionBuilder,
      (
        QueuedLessonRow,
        BaseReferences<_$AppDatabase, $QueuedLessonsTable, QueuedLessonRow>,
      ),
      QueuedLessonRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$QueuedLessonsTableTableManager get queuedLessons =>
      $$QueuedLessonsTableTableManager(_db, _db.queuedLessons);
}
