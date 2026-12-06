// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:dupe/features/online/domain/online_read.dart' as i1;
import 'package:dupe/core/database/tables/online_reads_table.drift.dart' as i2;
import 'package:dupe/core/database/tables/online_reads_table.dart' as i3;
import 'package:drift/src/runtime/query_builder/query_builder.dart' as i4;
import 'package:dupe/core/database/converters.dart' as i5;

typedef $$OnlineReadsTableTableCreateCompanionBuilder =
    i2.OnlineReadsTableCompanion Function({
      required String id,
      i0.Value<String?> userId,
      required DateTime createdAt,
      required DateTime updatedAt,
      i0.Value<DateTime?> deletedAt,
      i0.Value<bool> syncPending,
      required String title,
      i0.Value<i1.OnlineKind> kind,
      i0.Value<String?> lastChapter,
      i0.Value<DateTime?> readAt,
      i0.Value<i1.OnlineStatus> status,
      i0.Value<String?> lastUrl,
      i0.Value<String?> urlPattern,
      i0.Value<String?> anilistId,
      i0.Value<String?> mangaUpdatesId,
      i0.Value<String?> latestChapter,
      i0.Value<String?> seriesId,
      i0.Value<String?> notes,
      i0.Value<int> rowid,
    });
typedef $$OnlineReadsTableTableUpdateCompanionBuilder =
    i2.OnlineReadsTableCompanion Function({
      i0.Value<String> id,
      i0.Value<String?> userId,
      i0.Value<DateTime> createdAt,
      i0.Value<DateTime> updatedAt,
      i0.Value<DateTime?> deletedAt,
      i0.Value<bool> syncPending,
      i0.Value<String> title,
      i0.Value<i1.OnlineKind> kind,
      i0.Value<String?> lastChapter,
      i0.Value<DateTime?> readAt,
      i0.Value<i1.OnlineStatus> status,
      i0.Value<String?> lastUrl,
      i0.Value<String?> urlPattern,
      i0.Value<String?> anilistId,
      i0.Value<String?> mangaUpdatesId,
      i0.Value<String?> latestChapter,
      i0.Value<String?> seriesId,
      i0.Value<String?> notes,
      i0.Value<int> rowid,
    });

class $$OnlineReadsTableTableFilterComposer
    extends i0.Composer<i0.GeneratedDatabase, i2.$OnlineReadsTableTable> {
  $$OnlineReadsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<bool> get syncPending => $composableBuilder(
    column: $table.syncPending,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnWithTypeConverterFilters<i1.OnlineKind, i1.OnlineKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => i0.ColumnWithTypeConverterFilters(column),
  );

  i0.ColumnFilters<String> get lastChapter => $composableBuilder(
    column: $table.lastChapter,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnWithTypeConverterFilters<i1.OnlineStatus, i1.OnlineStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => i0.ColumnWithTypeConverterFilters(column),
  );

  i0.ColumnFilters<String> get lastUrl => $composableBuilder(
    column: $table.lastUrl,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get urlPattern => $composableBuilder(
    column: $table.urlPattern,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get anilistId => $composableBuilder(
    column: $table.anilistId,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get mangaUpdatesId => $composableBuilder(
    column: $table.mangaUpdatesId,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get latestChapter => $composableBuilder(
    column: $table.latestChapter,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => i0.ColumnFilters(column),
  );

  i0.ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => i0.ColumnFilters(column),
  );
}

class $$OnlineReadsTableTableOrderingComposer
    extends i0.Composer<i0.GeneratedDatabase, i2.$OnlineReadsTableTable> {
  $$OnlineReadsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<bool> get syncPending => $composableBuilder(
    column: $table.syncPending,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get lastChapter => $composableBuilder(
    column: $table.lastChapter,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get lastUrl => $composableBuilder(
    column: $table.lastUrl,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get urlPattern => $composableBuilder(
    column: $table.urlPattern,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get anilistId => $composableBuilder(
    column: $table.anilistId,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get mangaUpdatesId => $composableBuilder(
    column: $table.mangaUpdatesId,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get latestChapter => $composableBuilder(
    column: $table.latestChapter,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => i0.ColumnOrderings(column),
  );

  i0.ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => i0.ColumnOrderings(column),
  );
}

class $$OnlineReadsTableTableAnnotationComposer
    extends i0.Composer<i0.GeneratedDatabase, i2.$OnlineReadsTableTable> {
  $$OnlineReadsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  i0.GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  i0.GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  i0.GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  i0.GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  i0.GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  i0.GeneratedColumn<bool> get syncPending => $composableBuilder(
    column: $table.syncPending,
    builder: (column) => column,
  );

  i0.GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  i0.GeneratedColumnWithTypeConverter<i1.OnlineKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  i0.GeneratedColumn<String> get lastChapter => $composableBuilder(
    column: $table.lastChapter,
    builder: (column) => column,
  );

  i0.GeneratedColumn<DateTime> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);

  i0.GeneratedColumnWithTypeConverter<i1.OnlineStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  i0.GeneratedColumn<String> get lastUrl =>
      $composableBuilder(column: $table.lastUrl, builder: (column) => column);

  i0.GeneratedColumn<String> get urlPattern => $composableBuilder(
    column: $table.urlPattern,
    builder: (column) => column,
  );

  i0.GeneratedColumn<String> get anilistId =>
      $composableBuilder(column: $table.anilistId, builder: (column) => column);

  i0.GeneratedColumn<String> get mangaUpdatesId => $composableBuilder(
    column: $table.mangaUpdatesId,
    builder: (column) => column,
  );

  i0.GeneratedColumn<String> get latestChapter => $composableBuilder(
    column: $table.latestChapter,
    builder: (column) => column,
  );

  i0.GeneratedColumn<String> get seriesId =>
      $composableBuilder(column: $table.seriesId, builder: (column) => column);

  i0.GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$OnlineReadsTableTableTableManager
    extends
        i0.RootTableManager<
          i0.GeneratedDatabase,
          i2.$OnlineReadsTableTable,
          i1.OnlineRead,
          i2.$$OnlineReadsTableTableFilterComposer,
          i2.$$OnlineReadsTableTableOrderingComposer,
          i2.$$OnlineReadsTableTableAnnotationComposer,
          $$OnlineReadsTableTableCreateCompanionBuilder,
          $$OnlineReadsTableTableUpdateCompanionBuilder,
          (
            i1.OnlineRead,
            i0.BaseReferences<
              i0.GeneratedDatabase,
              i2.$OnlineReadsTableTable,
              i1.OnlineRead
            >,
          ),
          i1.OnlineRead,
          i0.PrefetchHooks Function()
        > {
  $$OnlineReadsTableTableTableManager(
    i0.GeneratedDatabase db,
    i2.$OnlineReadsTableTable table,
  ) : super(
        i0.TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              i2.$$OnlineReadsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => i2
              .$$OnlineReadsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              i2.$$OnlineReadsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                i0.Value<String> id = const i0.Value.absent(),
                i0.Value<String?> userId = const i0.Value.absent(),
                i0.Value<DateTime> createdAt = const i0.Value.absent(),
                i0.Value<DateTime> updatedAt = const i0.Value.absent(),
                i0.Value<DateTime?> deletedAt = const i0.Value.absent(),
                i0.Value<bool> syncPending = const i0.Value.absent(),
                i0.Value<String> title = const i0.Value.absent(),
                i0.Value<i1.OnlineKind> kind = const i0.Value.absent(),
                i0.Value<String?> lastChapter = const i0.Value.absent(),
                i0.Value<DateTime?> readAt = const i0.Value.absent(),
                i0.Value<i1.OnlineStatus> status = const i0.Value.absent(),
                i0.Value<String?> lastUrl = const i0.Value.absent(),
                i0.Value<String?> urlPattern = const i0.Value.absent(),
                i0.Value<String?> anilistId = const i0.Value.absent(),
                i0.Value<String?> mangaUpdatesId = const i0.Value.absent(),
                i0.Value<String?> latestChapter = const i0.Value.absent(),
                i0.Value<String?> seriesId = const i0.Value.absent(),
                i0.Value<String?> notes = const i0.Value.absent(),
                i0.Value<int> rowid = const i0.Value.absent(),
              }) => i2.OnlineReadsTableCompanion(
                id: id,
                userId: userId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                syncPending: syncPending,
                title: title,
                kind: kind,
                lastChapter: lastChapter,
                readAt: readAt,
                status: status,
                lastUrl: lastUrl,
                urlPattern: urlPattern,
                anilistId: anilistId,
                mangaUpdatesId: mangaUpdatesId,
                latestChapter: latestChapter,
                seriesId: seriesId,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                i0.Value<String?> userId = const i0.Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                i0.Value<DateTime?> deletedAt = const i0.Value.absent(),
                i0.Value<bool> syncPending = const i0.Value.absent(),
                required String title,
                i0.Value<i1.OnlineKind> kind = const i0.Value.absent(),
                i0.Value<String?> lastChapter = const i0.Value.absent(),
                i0.Value<DateTime?> readAt = const i0.Value.absent(),
                i0.Value<i1.OnlineStatus> status = const i0.Value.absent(),
                i0.Value<String?> lastUrl = const i0.Value.absent(),
                i0.Value<String?> urlPattern = const i0.Value.absent(),
                i0.Value<String?> anilistId = const i0.Value.absent(),
                i0.Value<String?> mangaUpdatesId = const i0.Value.absent(),
                i0.Value<String?> latestChapter = const i0.Value.absent(),
                i0.Value<String?> seriesId = const i0.Value.absent(),
                i0.Value<String?> notes = const i0.Value.absent(),
                i0.Value<int> rowid = const i0.Value.absent(),
              }) => i2.OnlineReadsTableCompanion.insert(
                id: id,
                userId: userId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                syncPending: syncPending,
                title: title,
                kind: kind,
                lastChapter: lastChapter,
                readAt: readAt,
                status: status,
                lastUrl: lastUrl,
                urlPattern: urlPattern,
                anilistId: anilistId,
                mangaUpdatesId: mangaUpdatesId,
                latestChapter: latestChapter,
                seriesId: seriesId,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<i2.$OnlineReadsTableTable, i1.OnlineRead>(table),
                  i0.BaseReferences<
                    i0.GeneratedDatabase,
                    i2.$OnlineReadsTableTable,
                    i1.OnlineRead
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OnlineReadsTableTableProcessedTableManager =
    i0.ProcessedTableManager<
      i0.GeneratedDatabase,
      i2.$OnlineReadsTableTable,
      i1.OnlineRead,
      i2.$$OnlineReadsTableTableFilterComposer,
      i2.$$OnlineReadsTableTableOrderingComposer,
      i2.$$OnlineReadsTableTableAnnotationComposer,
      $$OnlineReadsTableTableCreateCompanionBuilder,
      $$OnlineReadsTableTableUpdateCompanionBuilder,
      (
        i1.OnlineRead,
        i0.BaseReferences<
          i0.GeneratedDatabase,
          i2.$OnlineReadsTableTable,
          i1.OnlineRead
        >,
      ),
      i1.OnlineRead,
      i0.PrefetchHooks Function()
    >;

class $OnlineReadsTableTable extends i3.OnlineReadsTable
    with i0.TableInfo<$OnlineReadsTableTable, i1.OnlineRead> {
  @override
  final i0.GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OnlineReadsTableTable(this.attachedDatabase, [this._alias]);
  static const i0.VerificationMeta _idMeta = const i0.VerificationMeta('id');
  @override
  late final i0.GeneratedColumn<String> id = i0.GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _userIdMeta = const i0.VerificationMeta(
    'userId',
  );
  @override
  late final i0.GeneratedColumn<String> userId = i0.GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const i0.VerificationMeta _createdAtMeta = const i0.VerificationMeta(
    'createdAt',
  );
  @override
  late final i0.GeneratedColumn<DateTime> createdAt =
      i0.GeneratedColumn<DateTime>(
        'created_at',
        aliasedName,
        false,
        type: i0.DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const i0.VerificationMeta _updatedAtMeta = const i0.VerificationMeta(
    'updatedAt',
  );
  @override
  late final i0.GeneratedColumn<DateTime> updatedAt =
      i0.GeneratedColumn<DateTime>(
        'updated_at',
        aliasedName,
        false,
        type: i0.DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const i0.VerificationMeta _deletedAtMeta = const i0.VerificationMeta(
    'deletedAt',
  );
  @override
  late final i0.GeneratedColumn<DateTime> deletedAt =
      i0.GeneratedColumn<DateTime>(
        'deleted_at',
        aliasedName,
        true,
        type: i0.DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const i0.VerificationMeta _syncPendingMeta = const i0.VerificationMeta(
    'syncPending',
  );
  @override
  late final i0.GeneratedColumn<bool> syncPending = i0.GeneratedColumn<bool>(
    'sync_pending',
    aliasedName,
    false,
    type: i0.DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: i0.GeneratedColumn.constraintIsAlways(
      'CHECK ("sync_pending" IN (0, 1))',
    ),
    defaultValue: const i4.Constant(true),
  );
  static const i0.VerificationMeta _titleMeta = const i0.VerificationMeta(
    'title',
  );
  @override
  late final i0.GeneratedColumn<String> title = i0.GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final i0.GeneratedColumnWithTypeConverter<i1.OnlineKind, String> kind =
      i0.GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: i0.DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const i4.Constant('manga'),
      ).withConverter<i1.OnlineKind>(i2.$OnlineReadsTableTable.$converterkind);
  static const i0.VerificationMeta _lastChapterMeta = const i0.VerificationMeta(
    'lastChapter',
  );
  @override
  late final i0.GeneratedColumn<String> lastChapter =
      i0.GeneratedColumn<String>(
        'last_chapter',
        aliasedName,
        true,
        type: i0.DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const i0.VerificationMeta _readAtMeta = const i0.VerificationMeta(
    'readAt',
  );
  @override
  late final i0.GeneratedColumn<DateTime> readAt = i0.GeneratedColumn<DateTime>(
    'read_at',
    aliasedName,
    true,
    type: i0.DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final i0.GeneratedColumnWithTypeConverter<i1.OnlineStatus, String>
  status = i0.GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const i4.Constant('reading'),
  ).withConverter<i1.OnlineStatus>(i2.$OnlineReadsTableTable.$converterstatus);
  static const i0.VerificationMeta _lastUrlMeta = const i0.VerificationMeta(
    'lastUrl',
  );
  @override
  late final i0.GeneratedColumn<String> lastUrl = i0.GeneratedColumn<String>(
    'last_url',
    aliasedName,
    true,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const i0.VerificationMeta _urlPatternMeta = const i0.VerificationMeta(
    'urlPattern',
  );
  @override
  late final i0.GeneratedColumn<String> urlPattern = i0.GeneratedColumn<String>(
    'url_pattern',
    aliasedName,
    true,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const i0.VerificationMeta _anilistIdMeta = const i0.VerificationMeta(
    'anilistId',
  );
  @override
  late final i0.GeneratedColumn<String> anilistId = i0.GeneratedColumn<String>(
    'anilist_id',
    aliasedName,
    true,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const i0.VerificationMeta _mangaUpdatesIdMeta =
      const i0.VerificationMeta('mangaUpdatesId');
  @override
  late final i0.GeneratedColumn<String> mangaUpdatesId =
      i0.GeneratedColumn<String>(
        'manga_updates_id',
        aliasedName,
        true,
        type: i0.DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const i0.VerificationMeta _latestChapterMeta =
      const i0.VerificationMeta('latestChapter');
  @override
  late final i0.GeneratedColumn<String> latestChapter =
      i0.GeneratedColumn<String>(
        'latest_chapter',
        aliasedName,
        true,
        type: i0.DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const i0.VerificationMeta _seriesIdMeta = const i0.VerificationMeta(
    'seriesId',
  );
  @override
  late final i0.GeneratedColumn<String> seriesId = i0.GeneratedColumn<String>(
    'series_id',
    aliasedName,
    true,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const i0.VerificationMeta _notesMeta = const i0.VerificationMeta(
    'notes',
  );
  @override
  late final i0.GeneratedColumn<String> notes = i0.GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<i0.GeneratedColumn> get $columns => [
    id,
    userId,
    createdAt,
    updatedAt,
    deletedAt,
    syncPending,
    title,
    kind,
    lastChapter,
    readAt,
    status,
    lastUrl,
    urlPattern,
    anilistId,
    mangaUpdatesId,
    latestChapter,
    seriesId,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'online_reads';
  @override
  i0.VerificationContext validateIntegrity(
    i0.Insertable<i1.OnlineRead> instance, {
    bool isInserting = false,
  }) {
    final context = i0.VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('sync_pending')) {
      context.handle(
        _syncPendingMeta,
        syncPending.isAcceptableOrUnknown(
          data['sync_pending']!,
          _syncPendingMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('last_chapter')) {
      context.handle(
        _lastChapterMeta,
        lastChapter.isAcceptableOrUnknown(
          data['last_chapter']!,
          _lastChapterMeta,
        ),
      );
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    }
    if (data.containsKey('last_url')) {
      context.handle(
        _lastUrlMeta,
        lastUrl.isAcceptableOrUnknown(data['last_url']!, _lastUrlMeta),
      );
    }
    if (data.containsKey('url_pattern')) {
      context.handle(
        _urlPatternMeta,
        urlPattern.isAcceptableOrUnknown(data['url_pattern']!, _urlPatternMeta),
      );
    }
    if (data.containsKey('anilist_id')) {
      context.handle(
        _anilistIdMeta,
        anilistId.isAcceptableOrUnknown(data['anilist_id']!, _anilistIdMeta),
      );
    }
    if (data.containsKey('manga_updates_id')) {
      context.handle(
        _mangaUpdatesIdMeta,
        mangaUpdatesId.isAcceptableOrUnknown(
          data['manga_updates_id']!,
          _mangaUpdatesIdMeta,
        ),
      );
    }
    if (data.containsKey('latest_chapter')) {
      context.handle(
        _latestChapterMeta,
        latestChapter.isAcceptableOrUnknown(
          data['latest_chapter']!,
          _latestChapterMeta,
        ),
      );
    }
    if (data.containsKey('series_id')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<i0.GeneratedColumn> get $primaryKey => {id};
  @override
  i1.OnlineRead map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return i1.OnlineRead(
      id: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      title: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      kind: i2.$OnlineReadsTableTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          i0.DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      lastChapter: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}last_chapter'],
      ),
      readAt: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}read_at'],
      ),
      status: i2.$OnlineReadsTableTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          i0.DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      lastUrl: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}last_url'],
      ),
      urlPattern: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}url_pattern'],
      ),
      anilistId: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}anilist_id'],
      ),
      mangaUpdatesId: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}manga_updates_id'],
      ),
      latestChapter: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}latest_chapter'],
      ),
      seriesId: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}series_id'],
      ),
      notes: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      userId: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      syncPending: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.bool,
        data['${effectivePrefix}sync_pending'],
      )!,
    );
  }

  @override
  $OnlineReadsTableTable createAlias(String alias) {
    return $OnlineReadsTableTable(attachedDatabase, alias);
  }

  static i0.TypeConverter<i1.OnlineKind, String> $converterkind =
      const i5.DbEnumConverter(i1.OnlineKind.values);
  static i0.TypeConverter<i1.OnlineStatus, String> $converterstatus =
      const i5.DbEnumConverter(i1.OnlineStatus.values);
}

class OnlineReadsTableCompanion extends i0.UpdateCompanion<i1.OnlineRead> {
  final i0.Value<String> id;
  final i0.Value<String?> userId;
  final i0.Value<DateTime> createdAt;
  final i0.Value<DateTime> updatedAt;
  final i0.Value<DateTime?> deletedAt;
  final i0.Value<bool> syncPending;
  final i0.Value<String> title;
  final i0.Value<i1.OnlineKind> kind;
  final i0.Value<String?> lastChapter;
  final i0.Value<DateTime?> readAt;
  final i0.Value<i1.OnlineStatus> status;
  final i0.Value<String?> lastUrl;
  final i0.Value<String?> urlPattern;
  final i0.Value<String?> anilistId;
  final i0.Value<String?> mangaUpdatesId;
  final i0.Value<String?> latestChapter;
  final i0.Value<String?> seriesId;
  final i0.Value<String?> notes;
  final i0.Value<int> rowid;
  const OnlineReadsTableCompanion({
    this.id = const i0.Value.absent(),
    this.userId = const i0.Value.absent(),
    this.createdAt = const i0.Value.absent(),
    this.updatedAt = const i0.Value.absent(),
    this.deletedAt = const i0.Value.absent(),
    this.syncPending = const i0.Value.absent(),
    this.title = const i0.Value.absent(),
    this.kind = const i0.Value.absent(),
    this.lastChapter = const i0.Value.absent(),
    this.readAt = const i0.Value.absent(),
    this.status = const i0.Value.absent(),
    this.lastUrl = const i0.Value.absent(),
    this.urlPattern = const i0.Value.absent(),
    this.anilistId = const i0.Value.absent(),
    this.mangaUpdatesId = const i0.Value.absent(),
    this.latestChapter = const i0.Value.absent(),
    this.seriesId = const i0.Value.absent(),
    this.notes = const i0.Value.absent(),
    this.rowid = const i0.Value.absent(),
  });
  OnlineReadsTableCompanion.insert({
    required String id,
    this.userId = const i0.Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const i0.Value.absent(),
    this.syncPending = const i0.Value.absent(),
    required String title,
    this.kind = const i0.Value.absent(),
    this.lastChapter = const i0.Value.absent(),
    this.readAt = const i0.Value.absent(),
    this.status = const i0.Value.absent(),
    this.lastUrl = const i0.Value.absent(),
    this.urlPattern = const i0.Value.absent(),
    this.anilistId = const i0.Value.absent(),
    this.mangaUpdatesId = const i0.Value.absent(),
    this.latestChapter = const i0.Value.absent(),
    this.seriesId = const i0.Value.absent(),
    this.notes = const i0.Value.absent(),
    this.rowid = const i0.Value.absent(),
  }) : id = i0.Value(id),
       createdAt = i0.Value(createdAt),
       updatedAt = i0.Value(updatedAt),
       title = i0.Value(title);
  static i0.Insertable<i1.OnlineRead> custom({
    i0.Expression<String>? id,
    i0.Expression<String>? userId,
    i0.Expression<DateTime>? createdAt,
    i0.Expression<DateTime>? updatedAt,
    i0.Expression<DateTime>? deletedAt,
    i0.Expression<bool>? syncPending,
    i0.Expression<String>? title,
    i0.Expression<String>? kind,
    i0.Expression<String>? lastChapter,
    i0.Expression<DateTime>? readAt,
    i0.Expression<String>? status,
    i0.Expression<String>? lastUrl,
    i0.Expression<String>? urlPattern,
    i0.Expression<String>? anilistId,
    i0.Expression<String>? mangaUpdatesId,
    i0.Expression<String>? latestChapter,
    i0.Expression<String>? seriesId,
    i0.Expression<String>? notes,
    i0.Expression<int>? rowid,
  }) {
    return i0.RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (syncPending != null) 'sync_pending': syncPending,
      if (title != null) 'title': title,
      if (kind != null) 'kind': kind,
      if (lastChapter != null) 'last_chapter': lastChapter,
      if (readAt != null) 'read_at': readAt,
      if (status != null) 'status': status,
      if (lastUrl != null) 'last_url': lastUrl,
      if (urlPattern != null) 'url_pattern': urlPattern,
      if (anilistId != null) 'anilist_id': anilistId,
      if (mangaUpdatesId != null) 'manga_updates_id': mangaUpdatesId,
      if (latestChapter != null) 'latest_chapter': latestChapter,
      if (seriesId != null) 'series_id': seriesId,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  i2.OnlineReadsTableCompanion copyWith({
    i0.Value<String>? id,
    i0.Value<String?>? userId,
    i0.Value<DateTime>? createdAt,
    i0.Value<DateTime>? updatedAt,
    i0.Value<DateTime?>? deletedAt,
    i0.Value<bool>? syncPending,
    i0.Value<String>? title,
    i0.Value<i1.OnlineKind>? kind,
    i0.Value<String?>? lastChapter,
    i0.Value<DateTime?>? readAt,
    i0.Value<i1.OnlineStatus>? status,
    i0.Value<String?>? lastUrl,
    i0.Value<String?>? urlPattern,
    i0.Value<String?>? anilistId,
    i0.Value<String?>? mangaUpdatesId,
    i0.Value<String?>? latestChapter,
    i0.Value<String?>? seriesId,
    i0.Value<String?>? notes,
    i0.Value<int>? rowid,
  }) {
    return i2.OnlineReadsTableCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      syncPending: syncPending ?? this.syncPending,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      lastChapter: lastChapter ?? this.lastChapter,
      readAt: readAt ?? this.readAt,
      status: status ?? this.status,
      lastUrl: lastUrl ?? this.lastUrl,
      urlPattern: urlPattern ?? this.urlPattern,
      anilistId: anilistId ?? this.anilistId,
      mangaUpdatesId: mangaUpdatesId ?? this.mangaUpdatesId,
      latestChapter: latestChapter ?? this.latestChapter,
      seriesId: seriesId ?? this.seriesId,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    if (id.present) {
      map['id'] = i0.Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = i0.Variable<String>(userId.value);
    }
    if (createdAt.present) {
      map['created_at'] = i0.Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = i0.Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = i0.Variable<DateTime>(deletedAt.value);
    }
    if (syncPending.present) {
      map['sync_pending'] = i0.Variable<bool>(syncPending.value);
    }
    if (title.present) {
      map['title'] = i0.Variable<String>(title.value);
    }
    if (kind.present) {
      map['kind'] = i0.Variable<String>(
        i2.$OnlineReadsTableTable.$converterkind.toSql(kind.value),
      );
    }
    if (lastChapter.present) {
      map['last_chapter'] = i0.Variable<String>(lastChapter.value);
    }
    if (readAt.present) {
      map['read_at'] = i0.Variable<DateTime>(readAt.value);
    }
    if (status.present) {
      map['status'] = i0.Variable<String>(
        i2.$OnlineReadsTableTable.$converterstatus.toSql(status.value),
      );
    }
    if (lastUrl.present) {
      map['last_url'] = i0.Variable<String>(lastUrl.value);
    }
    if (urlPattern.present) {
      map['url_pattern'] = i0.Variable<String>(urlPattern.value);
    }
    if (anilistId.present) {
      map['anilist_id'] = i0.Variable<String>(anilistId.value);
    }
    if (mangaUpdatesId.present) {
      map['manga_updates_id'] = i0.Variable<String>(mangaUpdatesId.value);
    }
    if (latestChapter.present) {
      map['latest_chapter'] = i0.Variable<String>(latestChapter.value);
    }
    if (seriesId.present) {
      map['series_id'] = i0.Variable<String>(seriesId.value);
    }
    if (notes.present) {
      map['notes'] = i0.Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = i0.Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OnlineReadsTableCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('syncPending: $syncPending, ')
          ..write('title: $title, ')
          ..write('kind: $kind, ')
          ..write('lastChapter: $lastChapter, ')
          ..write('readAt: $readAt, ')
          ..write('status: $status, ')
          ..write('lastUrl: $lastUrl, ')
          ..write('urlPattern: $urlPattern, ')
          ..write('anilistId: $anilistId, ')
          ..write('mangaUpdatesId: $mangaUpdatesId, ')
          ..write('latestChapter: $latestChapter, ')
          ..write('seriesId: $seriesId, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class _$OnlineReadInsertable implements i0.Insertable<i1.OnlineRead> {
  i1.OnlineRead _object;
  _$OnlineReadInsertable(this._object);
  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    return i2.OnlineReadsTableCompanion(
      id: i0.Value(_object.id),
      userId: i0.Value(_object.userId),
      createdAt: i0.Value(_object.createdAt),
      updatedAt: i0.Value(_object.updatedAt),
      deletedAt: i0.Value(_object.deletedAt),
      syncPending: i0.Value(_object.syncPending),
      title: i0.Value(_object.title),
      kind: i0.Value(_object.kind),
      lastChapter: i0.Value(_object.lastChapter),
      readAt: i0.Value(_object.readAt),
      status: i0.Value(_object.status),
      lastUrl: i0.Value(_object.lastUrl),
      urlPattern: i0.Value(_object.urlPattern),
      anilistId: i0.Value(_object.anilistId),
      mangaUpdatesId: i0.Value(_object.mangaUpdatesId),
      latestChapter: i0.Value(_object.latestChapter),
      seriesId: i0.Value(_object.seriesId),
      notes: i0.Value(_object.notes),
    ).toColumns(false);
  }
}

extension OnlineReadToInsertable on i1.OnlineRead {
  _$OnlineReadInsertable toInsertable() {
    return _$OnlineReadInsertable(this);
  }
}
