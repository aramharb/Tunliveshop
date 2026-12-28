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

/// How many people follow a seller.
class FollowerCount extends ConsumerWidget {
  const FollowerCount({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(followerCountProvider(sellerId)).value ?? 0;
    return Text(
      AppLocalizations.of(context).followerCount('$count'),
      key: const Key('followerCount'),
    );
  }
}

/// Follow or unfollow a seller (P3-01). Not for the person's own shop.
class FollowButton extends ConsumerWidget {
  const FollowButton({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider).value?.id;
    if (me == null || me == sellerId) return const SizedBox.shrink();
    final following =
        ref.watch(followedSellersProvider).value?.contains(sellerId) ?? false;
    return following
        ? OutlinedButton.icon(
            key: const Key('unfollow'),
            icon: const Icon(Icons.check),
            label: Text(l10n.unfollow, textAlign: TextAlign.center),
            onPressed: () => _set(context, ref, me, follow: false),
          )
        : FilledButton.icon(
            key: const Key('follow'),
            icon: const Icon(Icons.add),
            label: Text(l10n.follow, textAlign: TextAlign.center),
            onPressed: () => _set(context, ref, me, follow: true),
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
  const BookmarkButton({
    this.itemId,
    this.liveId,
    this.color,
    this.heart = false,
    super.key,
  }) : assert((itemId == null) != (liveId == null), 'one id');

  final String? itemId;
  final String? liveId;
  final Color? color;

  /// A heart instead of a bookmark (the product card in a live).
  final bool heart;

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
      icon: Icon(heart ? Icons.favorite_border : Icons.bookmark_border),
      selectedIcon: Icon(
        heart ? Icons.favorite : Icons.bookmark,
        color: heart ? const Color(0xFFFF4D6A) : null,
      ),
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
        if (liveId case final id?) {
          shareLiveLink(ref, l10n, liveId: id, name: name);
        } else {
          unawaited(ref.read(shareServiceProvider).shareText(text));
        }
      },
    );
  }
}

/// Sends a live's link through the share sheet and counts the share for the
/// live's seller (P3-11).
void shareLiveLink(
  WidgetRef ref,
  AppLocalizations l10n, {
  required String liveId,
  required String name,
}) {
  final base = ref.read(appEnvProvider).shareBaseUrl;
  unawaited(
    ref
        .read(shareServiceProvider)
        .shareText(l10n.shareLiveText(name, liveLink(base, liveId))),
  );
  final user = ref.read(currentUserProvider).value;
  if (user != null) {
    unawaited(
      ref
          .read(socialRepositoryProvider)
          .countLiveShare(liveId: liveId, userId: user.id),
    );
  }
}

/// A small Follow pill for the live room header, white until followed.
class FollowPill extends ConsumerWidget {
  const FollowPill({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider).value?.id;
    if (me == null || me == sellerId) return const SizedBox.shrink();
    final following =
        ref.watch(followedSellersProvider).value?.contains(sellerId) ?? false;
    final style = FilledButton.styleFrom(
      backgroundColor: following ? Colors.white24 : Colors.white,
      foregroundColor: following ? Colors.white : Colors.black,
      minimumSize: const Size(0, 34),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      visualDensity: VisualDensity.compact,
      shape: const StadiumBorder(),
    );
    return FilledButton(
      key: Key(following ? 'unfollow' : 'follow'),
      style: style,
      onPressed: () => unawaited(() async {
        final r = await ref
            .read(socialRepositoryProvider)
            .setFollow(userId: me, sellerId: sellerId, follow: !following);
        if (context.mounted) _showFailure(context, r);
      }()),
      child: Text(following ? l10n.unfollow : l10n.follow),
    );
  }
}
