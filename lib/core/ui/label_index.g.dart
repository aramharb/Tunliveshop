// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'label_index.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(labelIndex)
final labelIndexProvider = LabelIndexProvider._();

final class LabelIndexProvider
    extends $FunctionalProvider<LabelIndex, LabelIndex, LabelIndex>
    with $Provider<LabelIndex> {
  LabelIndexProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'labelIndexProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$labelIndexHash();

  @$internal
  @override
  $ProviderElement<LabelIndex> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LabelIndex create(Ref ref) {
    return labelIndex(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LabelIndex value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LabelIndex>(value),
    );
  }
}

String _$labelIndexHash() => r'ef57197dc14e39d32f0fe92df22bb4a035f781dd';
