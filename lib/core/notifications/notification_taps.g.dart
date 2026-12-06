// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_taps.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Overridden in tests (no platform channel).

@ProviderFor(notificationTaps)
final notificationTapsProvider = NotificationTapsProvider._();

/// Overridden in tests (no platform channel).

final class NotificationTapsProvider
    extends
        $FunctionalProvider<
          NotificationTaps,
          NotificationTaps,
          NotificationTaps
        >
    with $Provider<NotificationTaps> {
  /// Overridden in tests (no platform channel).
  NotificationTapsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationTapsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationTapsHash();

  @$internal
  @override
  $ProviderElement<NotificationTaps> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NotificationTaps create(Ref ref) {
    return notificationTaps(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationTaps value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationTaps>(value),
    );
  }
}

String _$notificationTapsHash() => r'86420dd4787aa4b5597821cf46b407fafbef26fc';
