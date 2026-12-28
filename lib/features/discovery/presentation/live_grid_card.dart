import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/discovery/domain/ranking.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/social/presentation/social_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// A live in a two-column grid (Home, Discover): the seller on top, a tall
/// dark picture with a red "Live" badge and the viewers (or "coming" and a
/// bookmark for a planned live), then the title and category.
class LiveGridCard extends ConsumerWidget {
  const LiveGridCard({required this.live, this.reason, super.key});

  final LiveSession live;
  final RecommendReason? reason;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final seller = ref.watch(userNameProvider(live.sellerId));
    final why = reasonLabel(l10n, reason);
    final onAir = live.status == LiveStatus.live;
    return InkWell(
      key: Key('live-${live.id}'),
      borderRadius: BorderRadius.circular(10),
      // A live that is not on air has no room: its seller's shop instead.
      onTap: () => unawaited(
        context.push(
          onAir
              ? AppRoutes.liveRoomFor(live.id)
              : AppRoutes.shopFor(live.sellerId),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    child: Text(
                      seller.isEmpty ? '?' : seller.characters.first,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      seller,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AspectRatio(
              aspectRatio: 0.8,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [AppTheme.surface3, AppTheme.surface1],
                        ),
                      ),
                    ),
                    Center(
                      child: Icon(
                        onAir ? Icons.play_arrow_rounded : Icons.schedule,
                        size: 48,
                        color: Colors.white24,
                      ),
                    ),
                    PositionedDirectional(
                      top: 8,
                      start: 8,
                      child: onAir
                          ? _Pill(
                              color: AppTheme.live,
                              text:
                                  '${l10n.liveNowBadge} · '
                                  '${live.viewerCount}',
                            )
                          : _Pill(
                              color: Colors.black54,
                              text: l10n.homeUpcoming,
                            ),
                    ),
                    if (!onAir)
                      PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: BookmarkButton(liveId: live.id),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              live.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              categoryLabel(l10n, live.category),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(color: AppTheme.muted),
            ),
            if (why != null)
              Text(
                why,
                key: Key('forYouReason-${live.id}'),
                style: text.labelSmall,
              ),
          ],
        ),
      ),
    );
  }
}

/// Why a live was picked for the buyer, when it is worth showing.
String? reasonLabel(AppLocalizations l10n, RecommendReason? reason) =>
    switch (reason) {
      RecommendReason.followed => l10n.reasonFollowed,
      RecommendReason.interest => l10n.reasonInterest,
      RecommendReason.similar => l10n.reasonSimilar,
      RecommendReason.newSeller => l10n.reasonNewSeller,
      RecommendReason.popular || null => null,
    };

class _Pill extends StatelessWidget {
  const _Pill({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
