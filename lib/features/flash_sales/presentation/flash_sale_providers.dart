import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/flash_sales/domain/flash_sale.dart';

part 'flash_sale_providers.g.dart';

/// The live's latest flash sale, running or not.
@riverpod
Stream<FlashSale?> latestFlashSale(Ref ref, String liveId) =>
    ref.watch(flashSaleRepositoryProvider).watchLatest(liveId);
