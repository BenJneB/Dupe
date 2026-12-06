// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chapter_source.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Null when MangaUpdates is turned off. Overridden in tests.

@ProviderFor(chapterSource)
final chapterSourceProvider = ChapterSourceProvider._();

/// Null when MangaUpdates is turned off. Overridden in tests.

final class ChapterSourceProvider
    extends $FunctionalProvider<ChapterSource?, ChapterSource?, ChapterSource?>
    with $Provider<ChapterSource?> {
  /// Null when MangaUpdates is turned off. Overridden in tests.
  ChapterSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chapterSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chapterSourceHash();

  @$internal
  @override
  $ProviderElement<ChapterSource?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ChapterSource? create(Ref ref) {
    return chapterSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChapterSource? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChapterSource?>(value),
    );
  }
}

String _$chapterSourceHash() => r'a554b1970e5ce5e076cb4ee232383dbf47c16ca1';
