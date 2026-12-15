import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/shop/domain/shop.dart';

part 'shop_providers.g.dart';

/// The shop of [sellerId], or null when there is none yet.
@riverpod
Stream<Shop?> shop(Ref ref, String sellerId) =>
    ref.watch(shopRepositoryProvider).watchShop(sellerId);
