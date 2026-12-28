import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/media/image_picker_service.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/reviews/domain/review.dart';
import 'package:souk_live/features/reviews/presentation/review_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The buyer rates a delivered order (P3-05, scope 3.12): overall stars, the
/// four optional marks, a text and up to 3 photos.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({required this.orderId, super.key});

  final String orderId;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  final _id = const Uuid().v4();
  final _body = TextEditingController();
  var _draft = const ReviewDraft();
  var _sending = false;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reviewWrite)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          Text(
            l10n.reviewStars,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          StarRow(
            key: const ValueKey('stars'),
            value: _draft.stars,
            onChanged: (v) =>
                setState(() => _draft = _draft.copyWith(stars: v)),
          ),
          const SizedBox(height: 8),
          for (final a in ReviewAspect.values) ...[
            Text(aspectLabel(l10n, a)),
            StarRow(
              key: ValueKey('aspect-${a.name}'),
              value: _draft.aspects[a] ?? 0,
              onChanged: (v) => setState(
                () => _draft = _draft.copyWith(
                  aspects: {..._draft.aspects, a: v},
                ),
              ),
            ),
          ],
          AppSpacing.fieldGap,
          TextField(
            key: const Key('reviewBody'),
            controller: _body,
            maxLines: 4,
            maxLength: maxReviewLength,
            decoration: InputDecoration(labelText: l10n.reviewBody),
          ),
          AppSpacing.fieldGap,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, p) in _draft.photoUrls.indexed)
                InputChip(
                  avatar: CircleAvatar(backgroundImage: photoImage(p)),
                  label: Text('${i + 1}'),
                  onDeleted: () => setState(
                    () => _draft = _draft.copyWith(
                      photoUrls: [..._draft.photoUrls]..removeAt(i),
                    ),
                  ),
                ),
              if (_draft.photoUrls.length < maxReviewPhotos)
                ActionChip(
                  key: const Key('reviewAddPhoto'),
                  avatar: const Icon(Icons.add_a_photo_outlined),
                  label: Text(l10n.requestAddPhoto),
                  onPressed: () => unawaited(_addPhoto()),
                ),
            ],
          ),
          AppSpacing.actionGap,
          FilledButton(
            key: const Key('reviewSend'),
            onPressed: _draft.stars == 0 || _sending
                ? null
                : () => unawaited(_send()),
            child: Text(l10n.reviewSend),
          ),
        ],
      ),
    );
  }

  Future<void> _addPhoto() async {
    final path = await ref
        .read(imagePickerServiceProvider)
        .pick(fromCamera: false);
    if (path != null && mounted) {
      setState(
        () => _draft = _draft.copyWith(photoUrls: [..._draft.photoUrls, path]),
      );
    }
  }

  Future<void> _send() async {
    final me = ref.read(currentUserProvider).value?.id;
    if (me == null) return;
    setState(() => _sending = true);
    final r = await ref
        .read(reviewRepositoryProvider)
        .submitReview(
          id: _id,
          buyerId: me,
          orderId: widget.orderId,
          draft: _draft.copyWith(body: _body.text),
        );
    if (!mounted) return;
    setState(() => _sending = false);
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (r) {
          Ok() => l10n.reviewDone,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
    if (r is Ok) context.pop();
  }
}
