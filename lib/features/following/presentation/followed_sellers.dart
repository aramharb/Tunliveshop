import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/core/ui/load_failed.dart';
import 'package:souk_live/features/shop/presentation/shop_providers.dart';
import 'package:souk_live/features/social/presentation/social_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// "Suivies" on the profile (scope 14): every seller the buyer follows, in a
/// row that scrolls sideways so the settings below stay close.
class FollowedSellers extends ConsumerWidget {
  const FollowedSellers({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final followed = ref.watch(followedSellersProvider);
    final ids = followed.value?.toList() ?? const <String>[];
    final names = Theme.of(context).textTheme.bodySmall!;
    final nameHeight = MediaQuery.textScalerOf(context).scale(16) * 2;
    return Column(
      key: const Key('profileFollowing'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            l10n.profileFollowing,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (!followed.hasValue && followed.hasError)
          LoadFailed(
            error: followed.error,
            busy: followed.isLoading && !followed.retrying,
            onRetry: () => ref.invalidate(followedSellersProvider),
          )
        else if (!followed.hasValue)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (ids.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(
              l10n.profileFollowingEmpty,
              key: const Key('profileFollowingEmpty'),
              style: const TextStyle(color: AppTheme.muted),
            ),
          )
        else
          SizedBox(
            height: 64 + 6 + nameHeight + 16,
            child: ListView.builder(
              key: const Key('followedSellers'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: ids.length,
              itemBuilder: (context, i) =>
                  _Seller(sellerId: ids[i], nameStyle: names),
            ),
          ),
      ],
    );
  }
}

class _Seller extends ConsumerWidget {
  const _Seller({required this.sellerId, required this.nameStyle});

  final String sellerId;
  final TextStyle nameStyle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shopProvider(sellerId)).value;
    final String name = shop?.name ?? ref.watch(userNameProvider(sellerId));
    final logo = photoImage(shop?.logoUrl);
    return SizedBox(
      width: 92,
      child: InkWell(
        key: Key('followedSeller-$sellerId'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => unawaited(context.push(AppRoutes.shopFor(sellerId))),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundImage: logo,
                child: logo == null
                    ? Text(name.isEmpty ? '?' : name.characters.first)
                    : null,
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: nameStyle.copyWith(height: 1.2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
