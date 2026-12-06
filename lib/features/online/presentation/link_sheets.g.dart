// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'link_sheets.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// MangaUpdates search, asked by the user only.

@ProviderFor(mangaUpdatesSearch)
final mangaUpdatesSearchProvider = MangaUpdatesSearchFamily._();

/// MangaUpdates search, asked by the user only.

final class MangaUpdatesSearchProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SeriesMetadata>>,
          List<SeriesMetadata>,
          FutureOr<List<SeriesMetadata>>
        >
    with
        $FutureModifier<List<SeriesMetadata>>,
        $FutureProvider<List<SeriesMetadata>> {
  /// MangaUpdates search, asked by the user only.
  MangaUpdatesSearchProvider._({
    required MangaUpdatesSearchFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'mangaUpdatesSearchProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$mangaUpdatesSearchHash();

  @override
  String toString() {
    return r'mangaUpdatesSearchProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<SeriesMetadata>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SeriesMetadata>> create(Ref ref) {
    final argument = this.argument as String;
    return mangaUpdatesSearch(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MangaUpdatesSearchProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$mangaUpdatesSearchHash() =>
    r'44c07b415c19d69df1451dd1c2dcae8cc26343c8';

/// MangaUpdates search, asked by the user only.

final class MangaUpdatesSearchFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<SeriesMetadata>>, String> {
  MangaUpdatesSearchFamily._()
    : super(
        retry: null,
        name: r'mangaUpdatesSearchProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// MangaUpdates search, asked by the user only.

  MangaUpdatesSearchProvider call(String query) =>
      MangaUpdatesSearchProvider._(argument: query, from: this);

  @override
  String toString() => r'mangaUpdatesSearchProvider';
}
