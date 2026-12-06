// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'online_reads_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(onlineReadsRepository)
final onlineReadsRepositoryProvider = OnlineReadsRepositoryProvider._();

final class OnlineReadsRepositoryProvider
    extends
        $FunctionalProvider<
          OnlineReadsRepository,
          OnlineReadsRepository,
          OnlineReadsRepository
        >
    with $Provider<OnlineReadsRepository> {
  OnlineReadsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onlineReadsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onlineReadsRepositoryHash();

  @$internal
  @override
  $ProviderElement<OnlineReadsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OnlineReadsRepository create(Ref ref) {
    return onlineReadsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnlineReadsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnlineReadsRepository>(value),
    );
  }
}

String _$onlineReadsRepositoryHash() =>
    r'1d48a89369ff9bb13843c31cdb9554a3905fe33e';

/// Every read, last read first.

@ProviderFor(onlineReads)
final onlineReadsProvider = OnlineReadsProvider._();

/// Every read, last read first.

final class OnlineReadsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<OnlineRead>>,
          List<OnlineRead>,
          Stream<List<OnlineRead>>
        >
    with $FutureModifier<List<OnlineRead>>, $StreamProvider<List<OnlineRead>> {
  /// Every read, last read first.
  OnlineReadsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onlineReadsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onlineReadsHash();

  @$internal
  @override
  $StreamProviderElement<List<OnlineRead>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<OnlineRead>> create(Ref ref) {
    return onlineReads(ref);
  }
}

String _$onlineReadsHash() => r'dcd1eb20468a2f122bc2ab339a187764f2d1d0d7';

@ProviderFor(onlineRead)
final onlineReadProvider = OnlineReadFamily._();

final class OnlineReadProvider
    extends
        $FunctionalProvider<
          AsyncValue<OnlineRead?>,
          OnlineRead?,
          Stream<OnlineRead?>
        >
    with $FutureModifier<OnlineRead?>, $StreamProvider<OnlineRead?> {
  OnlineReadProvider._({
    required OnlineReadFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'onlineReadProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$onlineReadHash();

  @override
  String toString() {
    return r'onlineReadProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<OnlineRead?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<OnlineRead?> create(Ref ref) {
    final argument = this.argument as String;
    return onlineRead(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is OnlineReadProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$onlineReadHash() => r'c361797097dca4422dc88242704b9087d15b5f20';

final class OnlineReadFamily extends $Family
    with $FunctionalFamilyOverride<Stream<OnlineRead?>, String> {
  OnlineReadFamily._()
    : super(
        retry: null,
        name: r'onlineReadProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  OnlineReadProvider call(String id) =>
      OnlineReadProvider._(argument: id, from: this);

  @override
  String toString() => r'onlineReadProvider';
}

/// Reads linked to the collection series [seriesId] (its sheet shows them).

@ProviderFor(onlineReadsOfSeries)
final onlineReadsOfSeriesProvider = OnlineReadsOfSeriesFamily._();

/// Reads linked to the collection series [seriesId] (its sheet shows them).

final class OnlineReadsOfSeriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<OnlineRead>>,
          List<OnlineRead>,
          Stream<List<OnlineRead>>
        >
    with $FutureModifier<List<OnlineRead>>, $StreamProvider<List<OnlineRead>> {
  /// Reads linked to the collection series [seriesId] (its sheet shows them).
  OnlineReadsOfSeriesProvider._({
    required OnlineReadsOfSeriesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'onlineReadsOfSeriesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$onlineReadsOfSeriesHash();

  @override
  String toString() {
    return r'onlineReadsOfSeriesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<OnlineRead>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<OnlineRead>> create(Ref ref) {
    final argument = this.argument as String;
    return onlineReadsOfSeries(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is OnlineReadsOfSeriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$onlineReadsOfSeriesHash() =>
    r'7e014b7f3e9f6e954804a752ba3af4763a293450';

/// Reads linked to the collection series [seriesId] (its sheet shows them).

final class OnlineReadsOfSeriesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<OnlineRead>>, String> {
  OnlineReadsOfSeriesFamily._()
    : super(
        retry: null,
        name: r'onlineReadsOfSeriesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Reads linked to the collection series [seriesId] (its sheet shows them).

  OnlineReadsOfSeriesProvider call(String seriesId) =>
      OnlineReadsOfSeriesProvider._(argument: seriesId, from: this);

  @override
  String toString() => r'onlineReadsOfSeriesProvider';
}
