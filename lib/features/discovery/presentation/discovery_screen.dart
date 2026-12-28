import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/ui/category_picker.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/core/ui/tag_selector.dart';
import 'package:souk_live/features/discovery/presentation/active_filters.dart';
import 'package:souk_live/features/discovery/presentation/discovery_view_model.dart';
import 'package:souk_live/features/discovery/presentation/live_grid_card.dart';
import 'package:souk_live/features/discovery/presentation/product_strip.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/social/domain/social.dart';
import 'package:souk_live/features/social/presentation/social_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Buyer search: products and lives by words, category and filters (FE-22).
class DiscoveryScreen extends ConsumerStatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  ConsumerState<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends ConsumerState<DiscoveryScreen> {
  late final _query = TextEditingController(
    text: ref.read(discoveryViewModelProvider).filter.query,
  );

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(discoveryViewModelProvider.notifier);
    // A saved search opened from the saved page puts its words in the box.
    ref.listen(discoveryViewModelProvider.select((s) => s.filter.query), (
      _,
      query,
    ) {
      if (_query.text != query) _query.text = query;
    });
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.discoveryTitle),
        actions: const [_FilterButton(), _SaveSearchButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SearchBar(
              key: const Key('discoverySearch'),
              controller: _query,
              hintText: l10n.discoverySearchHint,
              leading: const Icon(Icons.search),
              onChanged: vm.setQuery,
            ),
          ),
          const _CategoryChips(),
          const Expanded(child: _Results()),
        ],
      ),
    );
  }
}

/// Keeps the current search under a name (P3-01); shown once something is
/// typed or a category is picked.
class _SaveSearchButton extends ConsumerWidget {
  const _SaveSearchButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(
      discoveryViewModelProvider.select((s) => s.filter),
    );
    final me = ref.watch(currentUserProvider).value?.id;
    if (me == null || !hasSearch(filter)) {
      return const SizedBox.shrink();
    }
    return IconButton(
      key: const Key('saveSearch'),
      tooltip: l10n.saveSearch,
      icon: const Icon(Icons.bookmark_add_outlined),
      onPressed: () => unawaited(_save(context, ref, me, filter)),
    );
  }

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    String me,
    LiveFilter filter,
  ) async {
    final l10n = AppLocalizations.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _NameDialog(
        initial: defaultSearchName(
          filter,
          category: (c) => categoryLabel(l10n, c),
          tag: (t) => tagLabel(l10n, t),
        ),
      ),
    );
    if (name == null || !context.mounted) return;
    final r = await ref
        .read(socialRepositoryProvider)
        .saveSearch(
          id: const Uuid().v4(),
          userId: me,
          name: name,
          filter: filter,
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (r) {
          Ok() => l10n.saveSearchDone,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }
}

/// Opens the filter sheet (P3-02); the badge counts the filters set there.
class _FilterButton extends ConsumerWidget {
  const _FilterButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(
      discoveryViewModelProvider.select((s) => s.filter),
    );
    final count = activeSheetFilters(filter);
    return IconButton(
      key: const Key('discoveryFilters'),
      tooltip: l10n.filterTitle,
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.tune),
      ),
      onPressed: () => unawaited(_open(context, ref, filter)),
    );
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    LiveFilter filter,
  ) async {
    final picked = await showModalBottomSheet<LiveFilter>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => FilterSheet(initial: filter),
    );
    if (picked == null) return;
    ref.read(discoveryViewModelProvider.notifier).applyFilter(picked);
  }
}

/// Tags, governorate, seller rating, Buy Now or auction and price range. Pops the
/// new filter on apply; the search words and category stay as they were.
class FilterSheet extends StatefulWidget {
  const FilterSheet({required this.initial, super.key});

  final LiveFilter initial;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late List<String> _tags = widget.initial.tags;
  late Governorate? _governorate = widget.initial.governorate;
  late double? _minRating = widget.initial.minRating;
  late SellingMethod? _format = widget.initial.format;
  late final _minPrice = TextEditingController(
    text: _dinars(widget.initial.minPriceMillimes),
  );
  late final _maxPrice = TextEditingController(
    text: _dinars(widget.initial.maxPriceMillimes),
  );

  static String _dinars(int? millimes) =>
      millimes == null ? '' : (millimes / 1000).toStringAsFixed(0);

  /// Whole or decimal dinars to millimes; empty or not a number is no limit.
  static int? _millimes(String text) {
    final value = double.tryParse(text.trim().replaceAll(',', '.'));
    if (value == null || value < 0) return null;
    return (value * 1000).round();
  }

  @override
  void dispose() {
    _minPrice.dispose();
    _maxPrice.dispose();
    super.dispose();
  }

  void _apply() {
    var min = _millimes(_minPrice.text);
    var max = _millimes(_maxPrice.text);
    if (min != null && max != null && min > max) (min, max) = (max, min);
    Navigator.of(context).pop(
      widget.initial.copyWith(
        tags: _tags,
        governorate: _governorate,
        minRating: _minRating,
        format: _format,
        minPriceMillimes: min,
        maxPriceMillimes: max,
      ),
    );
  }

  void _clear() => Navigator.of(context).pop(
    widget.initial.copyWith(
      tags: const [],
      governorate: null,
      minRating: null,
      format: null,
      minPriceMillimes: null,
      maxPriceMillimes: null,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = Theme.of(context).textTheme.titleSmall;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      // The buttons stay on screen: the choices above are a long list.
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.filterTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TagSelector(
                    key: const Key('filterTags'),
                    category: widget.initial.category,
                    selected: _tags,
                    onChanged: (tags) => setState(() => _tags = tags),
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.filterGovernorate, style: title),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final g in <Governorate?>[
                        null,
                        ...Governorate.values,
                      ])
                        ChoiceChip(
                          key: Key('filterGovernorate-${g?.name ?? 'any'}'),
                          label: Text(g?.label ?? l10n.filterAnyGovernorate),
                          selected: _governorate == g,
                          onSelected: (_) => setState(() => _governorate = g),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.filterRating, style: title),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final stars in <double?>[null, ...ratingSteps])
                        ChoiceChip(
                          key: Key('filterRating-${stars ?? 'any'}'),
                          label: Text(
                            stars == null
                                ? l10n.filterAny
                                : l10n.filterRatingAtLeast(starsText(stars)),
                          ),
                          selected: _minRating == stars,
                          onSelected: (_) => setState(() => _minRating = stars),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.filterFormat, style: title),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final method in <SellingMethod?>[
                        null,
                        ...SellingMethod.values,
                      ])
                        ChoiceChip(
                          key: Key('filterFormat-${method?.name ?? 'any'}'),
                          label: Text(
                            method == null
                                ? l10n.filterAny
                                : sellingMethodLabel(l10n, method),
                          ),
                          selected: _format == method,
                          onSelected: (_) => setState(() => _format = method),
                        ),
                    ],
                  ),
                  AppSpacing.fieldGap,
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('filterMinPrice'),
                          controller: _minPrice,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.filterMinPrice,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          key: const Key('filterMaxPrice'),
                          controller: _maxPrice,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.filterMaxPrice,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              overflowSpacing: 8,
              children: [
                TextButton(
                  key: const Key('filterClear'),
                  onPressed: _clear,
                  child: Text(l10n.filterClear),
                ),
                FilledButton(
                  key: const Key('filterApply'),
                  onPressed: _apply,
                  child: Text(l10n.filterApply),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.saveSearch),
      content: TextField(
        key: const Key('saveSearchName'),
        controller: _name,
        maxLength: 60,
        decoration: InputDecoration(labelText: l10n.saveSearchName),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('saveSearchConfirm'),
          onPressed: () => Navigator.of(context).pop(_name.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// "Kol chay" and the category groups, with a button that opens every
/// category at the end.
class _CategoryChips extends ConsumerWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(
      discoveryViewModelProvider.select((s) => s.filter.category),
    );
    final vm = ref.read(discoveryViewModelProvider.notifier);
    return Row(
      children: [
        Expanded(
          child: _ChipRow(
            chips: [
              for (final group in <String?>[null, ...Categories.groups])
                ChoiceChip(
                  key: Key('groupCategory-${group ?? 'all'}'),
                  label: Text(
                    group == null
                        ? l10n.categoryAll
                        : categoryLabel(l10n, group),
                  ),
                  selected:
                      (selected == null ? null : groupOf(selected)) == group,
                  onSelected: (_) => vm.setCategory(group),
                ),
            ],
          ),
        ),
        IconButton(
          key: const Key('openCategoryPicker'),
          tooltip: l10n.categoryPickerTitle,
          icon: const Icon(Icons.apps),
          onPressed: () async {
            final picked = await pickCategory(context, selected: selected);
            if (picked != null) vm.setCategory(picked);
          },
        ),
      ],
    );
  }
}

/// The subcategories of the chosen group; hidden until one is chosen.
class _LeafChips extends ConsumerWidget {
  const _LeafChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(
      discoveryViewModelProvider.select((s) => s.filter.category),
    );
    if (selected == null) return const SizedBox.shrink();
    final group = groupOf(selected);
    final leaves = Categories.leavesOf(group);
    if (leaves.isEmpty) return const SizedBox.shrink();
    final vm = ref.read(discoveryViewModelProvider.notifier);
    return _ChipRow(
      // Starts from the first chip again when the group changes.
      key: ValueKey(group),
      chips: [
        for (final id in [group, ...leaves])
          ChoiceChip(
            key: Key('leafCategory-$id'),
            label: Text(
              id == group
                  ? l10n.categoryWholeGroup(categoryLabel(l10n, group))
                  : categoryLabel(l10n, id),
            ),
            selected: selected == id,
            onSelected: (_) => vm.setCategory(id),
          ),
      ],
    );
  }
}

/// One line of chips that scrolls sideways.
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.chips, super.key});

  final List<Widget> chips;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 56,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      itemCount: chips.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (_, i) => chips[i],
    ),
  );
}

/// Everything under the search box: subcategories, filters in use, matching
/// products, then the lives.
class _Results extends ConsumerWidget {
  const _Results();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.read(discoveryViewModelProvider.notifier);
    return RefreshIndicator(
      onRefresh: vm.refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          // The chips and the products scroll sideways inside this list.
          if (n.metrics.axis == Axis.vertical && n.metrics.extentAfter < 400) {
            unawaited(vm.loadMore());
          }
          return false;
        },
        child: const CustomScrollView(
          key: Key('discoveryResults'),
          physics: AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _LeafChips()),
            SliverToBoxAdapter(child: ActiveFilters()),
            SliverToBoxAdapter(child: ProductStrip()),
            _LiveList(),
          ],
        ),
      ),
    );
  }
}

class _LiveList extends ConsumerWidget {
  const _LiveList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final (lives, nextPage, loading, failure) = ref.watch(
      discoveryViewModelProvider.select(
        (s) => (s.lives, s.nextPage, s.loading, s.failure),
      ),
    );
    final vm = ref.read(discoveryViewModelProvider.notifier);

    if (lives.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: loading
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      failure == null
                          ? l10n.discoveryEmpty
                          : failureText(l10n, failure),
                    ),
                    if (failure != null)
                      TextButton(
                        onPressed: () => unawaited(vm.refresh()),
                        child: Text(l10n.retry),
                      ),
                  ],
                ),
        ),
      );
    }

    final rows = (lives.length + 1) ~/ 2;
    // Two tall cards per row, like the home grid.
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        4,
        AppSpacing.page,
        16,
      ),
      sliver: SliverList.builder(
        itemCount: rows + (nextPage == null ? 0 : 1),
        itemBuilder: (context, index) {
          if (index == rows) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final i = index * 2;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: LiveGridCard(live: lives[i])),
              const SizedBox(width: 10),
              Expanded(
                child: i + 1 < lives.length
                    ? LiveGridCard(live: lives[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// One live in the discovery list.
class LiveTile extends ConsumerWidget {
  const LiveTile({required this.live, super.key});

  final LiveSession live;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final seller = ref.watch(userNameProvider(live.sellerId));
    final onAir = live.status == LiveStatus.live;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        key: Key('live-${live.id}'),
        // A live that is not on air has no room: its seller's shop instead.
        onTap: () => unawaited(
          context.push(
            onAir
                ? AppRoutes.liveRoomFor(live.id)
                : AppRoutes.shopFor(live.sellerId),
          ),
        ),
        leading: CircleAvatar(
          backgroundColor: onAir
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceContainerHighest,
          child: Icon(
            onAir ? Icons.videocam : Icons.schedule,
            color: onAir ? theme.colorScheme.onPrimary : null,
          ),
        ),
        title: Text(live.title),
        subtitle: Text(
          [
            l10n.sellerBy(seller),
            categoryLabel(l10n, live.category),
            if (onAir) l10n.viewerCount(live.viewerCount),
            if (live.status == LiveStatus.ended) l10n.liveEnded,
            if (live.status == LiveStatus.cancelled) l10n.liveCancelled,
          ].join(' · '),
        ),
        trailing: onAir
            ? Text(
                l10n.liveNowBadge,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              )
            : BookmarkButton(liveId: live.id),
      ),
    );
  }
}
