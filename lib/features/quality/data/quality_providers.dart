import 'dart:convert';

import 'package:dupe/core/database/database_provider.dart';
import 'package:dupe/core/metadata/metadata_providers.dart';
import 'package:dupe/features/collection/data/collection_repository.dart';
import 'package:dupe/features/collection/data/live_collection.dart';
import 'package:dupe/features/quality/data/isbn_assignment.dart';
import 'package:dupe/features/quality/domain/collection_quality.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'quality_providers.g.dart';

/// Gaps of the live collection, updated as it changes.
@riverpod
Future<CollectionQuality> collectionQuality(Ref ref) async {
  final c = await ref.watch(liveCollectionProvider.future);
  final ignored = await ref.watch(ignoredDuplicatesProvider.future);
  return computeQuality(c.items, c.series, ignoredDuplicates: ignored);
}

/// Duplicate groups the user said are wanted copies (`DuplicateGroup.key`),
/// kept on this device only (`app_settings`).
@Riverpod(keepAlive: true)
class IgnoredDuplicates extends _$IgnoredDuplicates {
  static const settingKey = 'quality_duplicates_ignored';

  @override
  Future<Set<String>> build() async {
    final raw = await ref.watch(appSettingsStoreProvider).get(settingKey);
    if (raw == null) return const {};
    try {
      return {...(jsonDecode(raw) as List<dynamic>).cast<String>()};
    } on Object {
      return const {};
    }
  }

  Future<void> add(String key) async {
    final next = {...await future, key};
    state = AsyncData(next);
    await ref
        .read(appSettingsStoreProvider)
        .set(settingKey, jsonEncode(next.toList()..sort()));
  }
}

/// Setting: mark the owned volumes without ISBN (dot on the series grid,
/// icon on series, books and authors in the lists). On by default (user's
/// choice, 2026-11-16).
@Riverpod(keepAlive: true)
class MissingIsbnInGrid extends _$MissingIsbnInGrid {
  static const settingKey = 'grid_missing_isbn';

  @override
  Future<bool> build() async => await ref
      .watch(appSettingsStoreProvider)
      .getBool(settingKey, orElse: true);

  Future<void> set({required bool on}) async {
    state = AsyncData(on);
    await ref.read(appSettingsStoreProvider).setBool(settingKey, value: on);
  }
}

@riverpod
IsbnAssignment isbnAssignment(Ref ref) => IsbnAssignment(
  ref.watch(collectionRepositoryProvider),
  ref.watch(metadataAggregatorProvider),
);
