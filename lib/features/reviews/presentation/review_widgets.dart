import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/reviews/domain/review.dart';
import 'package:souk_live/features/reviews/presentation/review_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

String aspectLabel(AppLocalizations l10n, ReviewAspect a) => switch (a) {
  ReviewAspect.quality => l10n.reviewQuality,
  ReviewAspect.communication => l10n.reviewCommunication,
  ReviewAspect.packaging => l10n.reviewPackaging,
  ReviewAspect.accuracy => l10n.reviewAccuracy,
};

/// Five stars, read-only, or tappable when [onChanged] is given.
class StarRow extends StatelessWidget {
  const StarRow({
    required this.value,
    this.onChanged,
    this.size = 20,
    super.key,
  });

  final int value;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          if (onChanged == null)
            Icon(
              i <= value ? Icons.star : Icons.star_border,
              size: size,
              color: color,
            )
          else
            IconButton(
              key: Key(
                '${key is ValueKey<String> ? (key! as ValueKey<String>).value : 'star'}-$i',
              ),
              visualDensity: VisualDensity.compact,
              icon: Icon(
                i <= value ? Icons.star : Icons.star_border,
                color: color,
              ),
              onPressed: () => onChanged!(i),
            ),
      ],
    );
  }
}

/// The average and count shown on a shop (P3-05).
class ShopRatingLine extends ConsumerWidget {
  const ShopRatingLine({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rating = ref.watch(shopRatingOfProvider(sellerId)).value;
    final average = rating?.average;
    if (rating == null || average == null) {
      return Text(l10n.reviewNone, key: const Key('shopRating'));
    }
    return Row(
      key: const Key('shopRating'),
      mainAxisSize: MainAxisSize.min,
      children: [
        StarRow(value: average.round(), size: 16),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            l10n.reviewAverage(average.toStringAsFixed(1), '${rating.count}'),
          ),
        ),
      ],
    );
  }
}

/// The shop's reviews. The shop's seller can answer; others can report.
class ShopReviews extends ConsumerWidget {
  const ShopReviews({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews =
        ref.watch(sellerReviewsProvider(sellerId)).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final r in reviews) ReviewTile(review: r)],
    );
  }
}

class ReviewTile extends ConsumerWidget {
  const ReviewTile({required this.review, super.key});

  final Review review;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider).value?.id;
    final buyer = ref.watch(userNameProvider(review.buyerId));
    final isSeller = me == review.sellerId;
    final theme = Theme.of(context);
    return Padding(
      key: Key('review-${review.id}'),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StarRow(value: review.stars, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.reviewVerifiedBuyer(buyer),
                  style: theme.textTheme.labelMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (me != null && !isSeller && me != review.buyerId)
                IconButton(
                  key: Key('reportReview-${review.id}'),
                  tooltip: l10n.reviewReport,
                  icon: const Icon(Icons.flag_outlined, size: 20),
                  onPressed: () => unawaited(_report(context, ref, me)),
                ),
              if (isSeller)
                TextButton(
                  key: Key('replyReview-${review.id}'),
                  onPressed: () => unawaited(_reply(context, ref, me!)),
                  child: Text(l10n.reviewReply),
                ),
            ],
          ),
          if (review.aspects.isNotEmpty)
            Text(
              [
                for (final MapEntry(:key, :value) in review.aspects.entries)
                  '${aspectLabel(l10n, key)} $value/5',
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
          if (review.body != null) Text(review.body!),
          if (review.photoUrls.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(
                spacing: 6,
                children: [
                  for (final p in review.photoUrls)
                    CircleAvatar(radius: 20, backgroundImage: photoImage(p)),
                ],
              ),
            ),
          if (review.sellerReply != null)
            Container(
              key: Key('reviewReply-${review.id}'),
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.all(8),
              color: theme.colorScheme.surfaceContainerHighest,
              child: Text(l10n.reviewSellerReply(review.sellerReply!)),
            ),
        ],
      ),
    );
  }

  Future<void> _reply(BuildContext context, WidgetRef ref, String me) async {
    final l10n = AppLocalizations.of(context);
    final text = await _askText(
      context,
      title: l10n.reviewReply,
      initial: review.sellerReply ?? '',
      fieldKey: const Key('replyField'),
    );
    if (text == null || !context.mounted) return;
    final r = await ref
        .read(reviewRepositoryProvider)
        .replyToReview(reviewId: review.id, sellerId: me, reply: text);
    if (context.mounted) _done(context, r, l10n.reviewReplyDone);
  }

  Future<void> _report(BuildContext context, WidgetRef ref, String me) async {
    final l10n = AppLocalizations.of(context);
    final text = await _askText(
      context,
      title: l10n.reviewReport,
      initial: '',
      fieldKey: const Key('reportField'),
    );
    if (text == null || !context.mounted) return;
    final r = await ref
        .read(reviewRepositoryProvider)
        .reportReview(reviewId: review.id, reporterId: me, reason: text);
    if (context.mounted) _done(context, r, l10n.reviewReportDone);
  }
}

void _done(BuildContext context, Result<Object?> r, String ok) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(switch (r) {
        Ok() => ok,
        Err(:final failure) => failureText(
          AppLocalizations.of(context),
          failure,
        ),
      }),
    ),
  );
}

Future<String?> _askText(
  BuildContext context, {
  required String title,
  required String initial,
  required Key fieldKey,
}) => showDialog<String>(
  context: context,
  builder: (context) =>
      _TextDialog(title: title, initial: initial, fieldKey: fieldKey),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.initial,
    required this.fieldKey,
  });

  final String title;
  final String initial;
  final Key fieldKey;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: widget.fieldKey,
        controller: _text,
        maxLines: 4,
        maxLength: maxReviewLength,
        decoration: const InputDecoration(contentPadding: AppSpacing.hintField),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('textDialogSend'),
          onPressed: () => Navigator.of(context).pop(_text.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// On the buyer's order: their review, or the button to write one.
class OrderReviewSection extends ConsumerWidget {
  const OrderReviewSection({
    required this.order,
    required this.userId,
    super.key,
  });

  final Order order;
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (order.buyerId != userId) return const SizedBox.shrink();
    final review = ref.watch(orderReviewProvider(order.id)).value;
    if (review != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(),
          Text(l10n.reviewMine, style: Theme.of(context).textTheme.titleSmall),
          ReviewTile(review: review),
        ],
      );
    }
    if (!canReview(order, userId)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.field),
      child: OutlinedButton.icon(
        key: const Key('writeReview'),
        icon: const Icon(Icons.star_outline),
        label: Text(l10n.reviewWrite),
        onPressed: () => unawaited(context.push(AppRoutes.reviewFor(order.id))),
      ),
    );
  }
}
