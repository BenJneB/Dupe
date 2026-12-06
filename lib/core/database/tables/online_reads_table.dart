import 'package:drift/drift.dart';
import 'package:dupe/core/database/converters.dart';
import 'package:dupe/core/database/tables/synced_columns.dart';
import 'package:dupe/features/online/domain/online_read.dart';

/// Series read online (schema v8, PLAN_V6 phase 49), synced.
@UseRowClass(OnlineRead, generateInsertable: true)
class OnlineReadsTable extends Table with SyncedColumns {
  @override
  String get tableName => 'online_reads';

  TextColumn get title => text()();
  TextColumn get kind => text()
      .map(const DbEnumConverter(OnlineKind.values))
      .withDefault(const Constant('manga'))();
  TextColumn get lastChapter => text().nullable()();
  DateTimeColumn get readAt => dateTime().nullable()();
  TextColumn get status => text()
      .map(const DbEnumConverter(OnlineStatus.values))
      .withDefault(const Constant('reading'))();
  TextColumn get lastUrl => text().nullable()();
  TextColumn get urlPattern => text().nullable()();
  TextColumn get anilistId => text().nullable()();
  TextColumn get mangaUpdatesId => text().nullable()();
  TextColumn get latestChapter => text().nullable()();
  TextColumn get seriesId => text().nullable()();
  TextColumn get notes => text().nullable()();
}
