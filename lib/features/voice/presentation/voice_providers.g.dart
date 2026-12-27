// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether speech is really recognised. The voice test build runs in mock
/// mode (no keys) but with the real engine, so this does not follow
/// `APP_MODE`: `--dart-define=VOICE_ENGINE=fake` asks for the fake one.

@ProviderFor(realVoiceEngine)
final realVoiceEngineProvider = RealVoiceEngineProvider._();

/// Whether speech is really recognised. The voice test build runs in mock
/// mode (no keys) but with the real engine, so this does not follow
/// `APP_MODE`: `--dart-define=VOICE_ENGINE=fake` asks for the fake one.

final class RealVoiceEngineProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether speech is really recognised. The voice test build runs in mock
  /// mode (no keys) but with the real engine, so this does not follow
  /// `APP_MODE`: `--dart-define=VOICE_ENGINE=fake` asks for the fake one.
  RealVoiceEngineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'realVoiceEngineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$realVoiceEngineHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return realVoiceEngine(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$realVoiceEngineHash() => r'9e3cd14154ffef7a4418286a482c99c3833ce7c0';

/// Makes a recogniser; the one who asks for it disposes it.

@ProviderFor(speechRecognizerFactory)
final speechRecognizerFactoryProvider = SpeechRecognizerFactoryProvider._();

/// Makes a recogniser; the one who asks for it disposes it.

final class SpeechRecognizerFactoryProvider
    extends
        $FunctionalProvider<
          SpeechRecognizer Function(),
          SpeechRecognizer Function(),
          SpeechRecognizer Function()
        >
    with $Provider<SpeechRecognizer Function()> {
  /// Makes a recogniser; the one who asks for it disposes it.
  SpeechRecognizerFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'speechRecognizerFactoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$speechRecognizerFactoryHash();

  @$internal
  @override
  $ProviderElement<SpeechRecognizer Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SpeechRecognizer Function() create(Ref ref) {
    return speechRecognizerFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SpeechRecognizer Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SpeechRecognizer Function()>(value),
    );
  }
}

String _$speechRecognizerFactoryHash() =>
    r'06830ae6bf7414c643f76ee4a7919fefc5f4868d';

@ProviderFor(voiceMic)
final voiceMicProvider = VoiceMicProvider._();

final class VoiceMicProvider
    extends $FunctionalProvider<VoiceMic, VoiceMic, VoiceMic>
    with $Provider<VoiceMic> {
  VoiceMicProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceMicProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceMicHash();

  @$internal
  @override
  $ProviderElement<VoiceMic> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VoiceMic create(Ref ref) {
    return voiceMic(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VoiceMic value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VoiceMic>(value),
    );
  }
}

String _$voiceMicHash() => r'9a7bbbe4fabbaf7a0288558592359f6bb127764a';

@ProviderFor(voiceModelStore)
final voiceModelStoreProvider = VoiceModelStoreProvider._();

final class VoiceModelStoreProvider
    extends
        $FunctionalProvider<VoiceModelStore, VoiceModelStore, VoiceModelStore>
    with $Provider<VoiceModelStore> {
  VoiceModelStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceModelStoreProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceModelStoreHash();

  @$internal
  @override
  $ProviderElement<VoiceModelStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VoiceModelStore create(Ref ref) {
    return voiceModelStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VoiceModelStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VoiceModelStore>(value),
    );
  }
}

String _$voiceModelStoreHash() => r'74813867a0556d0206e95186417fcb8a502471f3';

@ProviderFor(voiceTestStore)
final voiceTestStoreProvider = VoiceTestStoreProvider._();

final class VoiceTestStoreProvider
    extends $FunctionalProvider<VoiceTestStore, VoiceTestStore, VoiceTestStore>
    with $Provider<VoiceTestStore> {
  VoiceTestStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceTestStoreProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceTestStoreHash();

  @$internal
  @override
  $ProviderElement<VoiceTestStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VoiceTestStore create(Ref ref) {
    return voiceTestStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VoiceTestStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VoiceTestStore>(value),
    );
  }
}

String _$voiceTestStoreHash() => r'128795b9cc79f6b8881354e6bb829e684beaf204';

/// The one-time download of the speech model.

@ProviderFor(VoiceModel)
final voiceModelProvider = VoiceModelProvider._();

/// The one-time download of the speech model.
final class VoiceModelProvider
    extends $NotifierProvider<VoiceModel, VoiceModelState> {
  /// The one-time download of the speech model.
  VoiceModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceModelHash();

  @$internal
  @override
  VoiceModel create() => VoiceModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VoiceModelState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VoiceModelState>(value),
    );
  }
}

String _$voiceModelHash() => r'6e2e139f13a82b574c0ce2a838c56eeb0d684d74';

/// The one-time download of the speech model.

abstract class _$VoiceModel extends $Notifier<VoiceModelState> {
  VoiceModelState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<VoiceModelState, VoiceModelState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<VoiceModelState, VoiceModelState>,
              VoiceModelState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
