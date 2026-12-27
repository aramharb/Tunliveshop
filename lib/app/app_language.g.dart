// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_language.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(languageStore)
final languageStoreProvider = LanguageStoreProvider._();

final class LanguageStoreProvider
    extends $FunctionalProvider<LanguageStore, LanguageStore, LanguageStore>
    with $Provider<LanguageStore> {
  LanguageStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'languageStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$languageStoreHash();

  @$internal
  @override
  $ProviderElement<LanguageStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LanguageStore create(Ref ref) {
    return languageStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LanguageStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LanguageStore>(value),
    );
  }
}

String _$languageStoreHash() => r'f6b545188cf53f7f8f7421a66e86345c26028f68';

/// The language read at start-up; `main` overrides it with the saved one.

@ProviderFor(savedLanguage)
final savedLanguageProvider = SavedLanguageProvider._();

/// The language read at start-up; `main` overrides it with the saved one.

final class SavedLanguageProvider
    extends $FunctionalProvider<AppLanguage, AppLanguage, AppLanguage>
    with $Provider<AppLanguage> {
  /// The language read at start-up; `main` overrides it with the saved one.
  SavedLanguageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savedLanguageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savedLanguageHash();

  @$internal
  @override
  $ProviderElement<AppLanguage> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppLanguage create(Ref ref) {
    return savedLanguage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLanguage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLanguage>(value),
    );
  }
}

String _$savedLanguageHash() => r'56967ed5acf2d99d115e567b2befc26aa658d756';

/// The language the app shows now. Changing it redraws the app at once,
/// without a restart, and saves the choice for the next launch.

@ProviderFor(AppLanguageChoice)
final appLanguageChoiceProvider = AppLanguageChoiceProvider._();

/// The language the app shows now. Changing it redraws the app at once,
/// without a restart, and saves the choice for the next launch.
final class AppLanguageChoiceProvider
    extends $NotifierProvider<AppLanguageChoice, AppLanguage> {
  /// The language the app shows now. Changing it redraws the app at once,
  /// without a restart, and saves the choice for the next launch.
  AppLanguageChoiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLanguageChoiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLanguageChoiceHash();

  @$internal
  @override
  AppLanguageChoice create() => AppLanguageChoice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLanguage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLanguage>(value),
    );
  }
}

String _$appLanguageChoiceHash() => r'e22c71a516fe9496db92aa25f984dc91bcddfd41';

/// The language the app shows now. Changing it redraws the app at once,
/// without a restart, and saves the choice for the next launch.

abstract class _$AppLanguageChoice extends $Notifier<AppLanguage> {
  AppLanguage build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppLanguage, AppLanguage>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppLanguage, AppLanguage>,
              AppLanguage,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
