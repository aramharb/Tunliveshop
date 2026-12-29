import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/discovery/presentation/discovery_view_model.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Discover's filters in use, one chip each; a tap removes it and searches
/// again.
class ActiveFilters extends ConsumerWidget {
  const ActiveFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ActiveFilterChips(
    filter: ref.watch(discoveryViewModelProvider.select((s) => s.filter)),
    onChange: ref.read(discoveryViewModelProvider.notifier).change,
  );
}

/// One chip per filter in use in [filter]; a tap removes that filter through
/// [onChange]. On one line that scrolls sideways when [scroll] is set (the
/// Live tab's top bar), otherwise wrapped on several lines.
class ActiveFilterChips extends StatelessWidget {
  const ActiveFilterChips({
    required this.filter,
    required this.onChange,
    this.showCategory = true,
    this.scroll = false,
    super.key,
  });

  final LiveFilter filter;
  final void Function(LiveFilter Function(LiveFilter filter) edit) onChange;

  /// Off where the category already shows as a picked chip.
  final bool showCategory;
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = filter;
    final min = f.minPriceMillimes;
    final max = f.maxPriceMillimes;
    final chips = <(String, String, LiveFilter Function(LiveFilter))>[
      if (f.category case final category? when showCategory)
        (
          'category',
          categoryLabel(l10n, category),
          (f) => f.copyWith(category: null),
        ),
      for (final tag in f.tags)
        (
          'tag-$tag',
          tagLabel(l10n, tag),
          (f) => f.copyWith(
            tags: [
              for (final t in f.tags)
                if (t != tag) t,
            ],
          ),
        ),
      if (f.governorate case final governorate?)
        (
          'governorate',
          governorate.label,
          (f) => f.copyWith(governorate: null),
        ),
      if (f.minRating case final stars?)
        (
          'rating',
          l10n.filterRatingAtLeast(starsText(stars)),
          (f) => f.copyWith(minRating: null),
        ),
      if (f.format case final format?)
        (
          'format',
          sellingMethodLabel(l10n, format),
          (f) => f.copyWith(format: null),
        ),
      if (min != null || max != null)
        (
          'price',
          [
            if (min != null) '≥ ${formatMillimes(min)}',
            if (max != null) '≤ ${formatMillimes(max)}',
          ].join(' · '),
          (f) => f.copyWith(minPriceMillimes: null, maxPriceMillimes: null),
        ),
    ];
    if (chips.isEmpty) return const SizedBox.shrink();
    final widgets = [
      for (final (id, label, remove) in chips)
        InputChip(
          key: Key('activeFilter-$id'),
          label: Text(label),
          deleteIcon: const Icon(Icons.close, size: 18),
          deleteButtonTooltipMessage: l10n.filterRemove,
          onDeleted: () => onChange(remove),
          onPressed: () => onChange(remove),
        ),
    ];
    if (scroll) {
      return SizedBox(
        height: 48,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          itemCount: widgets.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, i) => Center(child: widgets[i]),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Wrap(spacing: 8, children: widgets),
    );
  }
}

/// `4` or `4.5`.
String starsText(double stars) =>
    stars == stars.roundToDouble() ? '${stars.round()}' : '$stars';
