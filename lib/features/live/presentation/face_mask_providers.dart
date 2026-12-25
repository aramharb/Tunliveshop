import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/features/live/data/face_mask_processor.dart';
import 'package:souk_live/features/live/data/face_mask_store.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';

part 'face_mask_providers.g.dart';

@Riverpod(keepAlive: true)
FaceMaskStore faceMaskStore(Ref ref) => const FaceMaskStoreImpl();

/// Whether this phone can mask the seller's face (scope 18.4). The button is
/// hidden when it cannot.
@Riverpod(keepAlive: true)
Future<bool> faceMaskSupported(Ref ref) async =>
    ref.watch(useDeviceCameraProvider) && await FaceMaskProcessor.isSupported();

/// The seller's face mask choice: off the first time, then the last one.
/// Every camera waits for it before it opens.
@Riverpod(keepAlive: true)
class FaceMaskChoice extends _$FaceMaskChoice {
  @override
  Future<bool> build() async {
    if (!await ref.watch(faceMaskSupportedProvider.future)) return false;
    try {
      return await ref.watch(faceMaskStoreProvider).read();
    } on Object catch (error) {
      // The choice may have been on: hide too much, never too little.
      appLogger.w('Face mask choice not read, turned on', error: error);
      return true;
    }
  }

  Future<void> choose({required bool on}) async {
    state = AsyncData(on);
    try {
      await ref.read(faceMaskStoreProvider).write(on: on);
    } on Object catch (error) {
      appLogger.w('Face mask choice not saved', error: error);
    }
  }
}
