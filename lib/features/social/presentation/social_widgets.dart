import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/share/share_service.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/social/domain/social.dart';
import 'package:souk_live/features/social/presentation/social_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

void _showFailure(BuildContext context, Result<Object?> result) {
  if (result case Err(:final failure) when context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(failureText(AppLocalizations.of(context), failure)),
      ),
    );
  }
}

/// Follow or unfollow a seller, with their follower count (P3-01). Hidden
/// on the person's own shop.
class FollowButton extends ConsumerWidget {
  const FollowButton({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider).value?.id;
    final count = ref.watch(followerCountProvider(sellerId)).value ?? 0;
    final following =
        ref.watch(followedSellersProvider).value?.contains(sellerId) ?? false;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.followerCount('$count'), key: const Key('followerCount')),
        if (me != null && me != sellerId) ...[
          const SizedBox(width: 8),
          if (following)
            OutlinedButton.icon(
              key: const Key('unfollow'),
              icon: const Icon(Icons.check),
              label: Text(l10n.unfollow),
              onPressed: () => _set(context, ref, me, follow: false),
            )
          else
            FilledButton.icon(
              key: const Key('follow'),
              icon: const Icon(Icons.add),
              label: Text(l10n.follow),
              onPressed: () => _set(context, ref, me, follow: true),
            ),
        ],
      ],
    );
  }

  void _set(
    BuildContext context,
    WidgetRef ref,
    String me, {
    required bool follow,
  }) {
    unawaited(() async {
      final r = await ref
          .read(socialRepositoryProvider)
          .setFollow(userId: me, sellerId: sellerId, follow: follow);
      if (context.mounted) _showFailure(context, r);
    }());
  }
}

/// Keep or drop a product or an upcoming live (exactly one id is given).
class BookmarkButton extends ConsumerWidget {
  const BookmarkButton({this.itemId, this.liveId, this.color, super.key})
    : assert((itemId == null) != (liveId == null), 'one id');

  final String? itemId;
  final String? liveId;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider).value?.id;
    if (me == null) return const SizedBox.shrink();
    final on = (ref.watch(myBookmarksProvider).value ?? const <Bookmark>[]).any(
      (b) => b.itemId == itemId && b.liveId == liveId,
    );
    return IconButton(
      key: Key('bookmark-${itemId ?? liveId}'),
      color: color,
      tooltip: on ? l10n.unbookmark : l10n.bookmark,
      isSelected: on,
      icon: const Icon(Icons.bookmark_border),
      selectedIcon: const Icon(Icons.bookmark),
      onPressed: () => unawaited(() async {
        final r = await ref
            .read(socialRepositoryProvider)
            .setBookmark(userId: me, itemId: itemId, liveId: liveId, on: !on);
        if (context.mounted) _showFailure(context, r);
      }()),
    );
  }
}

/// Sends a link to a shop or a live through the phone's share sheet.
class ShareLinkButton extends ConsumerWidget {
  const ShareLinkButton.shop({
    required String this.sellerId,
    required this.name,
    this.color,
    super.key,
  }) : liveId = null;

  const ShareLinkButton.live({
    required String this.liveId,
    required this.name,
    this.color,
    super.key,
  }) : sellerId = null;

  final String? sellerId;
  final String? liveId;
  final String name;
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final base = ref.watch(appEnvProvider).shareBaseUrl;
    final sellerId = this.sellerId;
    final text = sellerId != null
        ? l10n.shareShopText(name, shopLink(base, sellerId))
        : l10n.shareLiveText(name, liveLink(base, liveId!));
    return IconButton(
      key: Key(sellerId != null ? 'shareShop' : 'shareLive'),
      color: color,
      tooltip: sellerId != null ? l10n.shareShop : l10n.shareLive,
      icon: const Icon(Icons.share_outlined),
      onPressed: () {
        unawaited(ref.read(shareServiceProvider).shareText(text));
        // A live's seller sees how many people shared it (P3-11).
        final user = ref.read(currentUserProvider).value;
        if (liveId case final id? when user != null) {
          unawaited(
            ref
                .read(socialRepositoryProvider)
                .countLiveShare(liveId: id, userId: user.id),
          );
        }
      },
    );
  }
}
