// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'share_receiver.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Overridden in tests (no platform channel).

@ProviderFor(shareReceiver)
final shareReceiverProvider = ShareReceiverProvider._();

/// Overridden in tests (no platform channel).

final class ShareReceiverProvider
    extends $FunctionalProvider<ShareReceiver, ShareReceiver, ShareReceiver>
    with $Provider<ShareReceiver> {
  /// Overridden in tests (no platform channel).
  ShareReceiverProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shareReceiverProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shareReceiverHash();

  @$internal
  @override
  $ProviderElement<ShareReceiver> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ShareReceiver create(Ref ref) {
    return shareReceiver(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShareReceiver value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShareReceiver>(value),
    );
  }
}

String _$shareReceiverHash() => r'e9890dec442f6e3fdb007b3fd08254499a4c652f';
