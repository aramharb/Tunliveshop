// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_test_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Runs the recognition test of P4-10 on this phone.

@ProviderFor(VoiceTest)
final voiceTestProvider = VoiceTestProvider._();

/// Runs the recognition test of P4-10 on this phone.
final class VoiceTestProvider
    extends $NotifierProvider<VoiceTest, VoiceTestState> {
  /// Runs the recognition test of P4-10 on this phone.
  VoiceTestProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceTestProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceTestHash();

  @$internal
  @override
  VoiceTest create() => VoiceTest();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VoiceTestState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VoiceTestState>(value),
    );
  }
}

String _$voiceTestHash() => r'd65b8a8f426e264d8a2c876c362aa1949bef035a';

/// Runs the recognition test of P4-10 on this phone.

abstract class _$VoiceTest extends $Notifier<VoiceTestState> {
  VoiceTestState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<VoiceTestState, VoiceTestState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<VoiceTestState, VoiceTestState>,
              VoiceTestState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
