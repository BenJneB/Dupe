// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clipboard_offer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// PC: offer the address copied in the clipboard when the app comes back
/// to the foreground (PLAN_V6 phase 49). Off by default; the clipboard is
/// never read in the background.

@ProviderFor(ClipboardOfferSetting)
final clipboardOfferSettingProvider = ClipboardOfferSettingProvider._();

/// PC: offer the address copied in the clipboard when the app comes back
/// to the foreground (PLAN_V6 phase 49). Off by default; the clipboard is
/// never read in the background.
final class ClipboardOfferSettingProvider
    extends $AsyncNotifierProvider<ClipboardOfferSetting, bool> {
  /// PC: offer the address copied in the clipboard when the app comes back
  /// to the foreground (PLAN_V6 phase 49). Off by default; the clipboard is
  /// never read in the background.
  ClipboardOfferSettingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clipboardOfferSettingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clipboardOfferSettingHash();

  @$internal
  @override
  ClipboardOfferSetting create() => ClipboardOfferSetting();
}

String _$clipboardOfferSettingHash() =>
    r'0bfbc8646845a5eed5a1d1ba27710dddfa16b0fe';

/// PC: offer the address copied in the clipboard when the app comes back
/// to the foreground (PLAN_V6 phase 49). Off by default; the clipboard is
/// never read in the background.

abstract class _$ClipboardOfferSetting extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Text of the clipboard. Overridden in tests.

@ProviderFor(clipboardText)
final clipboardTextProvider = ClipboardTextProvider._();

/// Text of the clipboard. Overridden in tests.

final class ClipboardTextProvider
    extends
        $FunctionalProvider<
          Future<String?> Function(),
          Future<String?> Function(),
          Future<String?> Function()
        >
    with $Provider<Future<String?> Function()> {
  /// Text of the clipboard. Overridden in tests.
  ClipboardTextProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clipboardTextProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clipboardTextHash();

  @$internal
  @override
  $ProviderElement<Future<String?> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Future<String?> Function() create(Ref ref) {
    return clipboardText(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Future<String?> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Future<String?> Function()>(value),
    );
  }
}

String _$clipboardTextHash() => r'faa1eaf8dd11e2e46b1d10b410dd22bf2cccb8c5';
