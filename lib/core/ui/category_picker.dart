import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/text/arabizi.dart';
import 'package:souk_live/core/ui/category_icons.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/core/ui/label_index.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Opens the category sheet; null when it is closed without choosing.
Future<String?> pickCategory(BuildContext context, {String? selected}) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => CategoryPicker(selected: selected),
    );

/// Every category: groups with their icon, a tap opens one to choose the
/// whole group or one of its subcategories. The search box finds them by
/// name in any app language. Pops the chosen id.
class CategoryPicker extends ConsumerStatefulWidget {
  const CategoryPicker({this.selected, super.key});

  final String? selected;

  @override
  ConsumerState<CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends ConsumerState<CategoryPicker> {
  late String? _open = widget.selected == null
      ? null
      : groupOf(widget.selected!);

  /// Each typed word, with the categories it names in any language.
  Map<String, Set<String>> _words = const {};

  /// The leaves of [group] to show, or null when the group is left out.
  /// Every typed word must be in the leaf's name or its group's; a group
  /// found by its own name shows all its leaves.
  List<String>? _leaves(AppLocalizations l10n, String group) {
    final leaves = Categories.leavesOf(group);
    if (_words.isEmpty) return leaves;
    bool named(String id, String word) =>
        normalizeArabizi(categoryLabel(l10n, id)).contains(word) ||
        _words[word]!.contains(id);
    final words = _words.keys;
    if (words.every((w) => named(group, w))) return leaves;
    final found = [
      for (final leaf in leaves)
        if (words.every((w) => named(leaf, w) || named(group, w))) leaf,
    ];
    return found.isEmpty ? null : found;
  }

  void _search(String text) {
    final labels = ref.read(labelIndexProvider).resolve(text);
    setState(
      () => _words = {
        for (final MapEntry(:key, :value) in labels.entries)
          key: value.categories,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shown = {
      for (final group in Categories.groups) group: ?_leaves(l10n, group),
    };
    final groups = shown.keys.toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.85,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: Text(
                l10n.categoryPickerTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.field,
                AppSpacing.page,
                4,
              ),
              child: TextField(
                key: const Key('categoryPickerSearch'),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.categoryPickerSearch,
                  contentPadding: AppSpacing.hintField,
                ),
                onChanged: _search,
              ),
            ),
            Expanded(
              child: groups.isEmpty
                  ? Center(child: Text(l10n.categoryPickerEmpty))
                  : ListView.builder(
                      key: const Key('categoryPickerList'),
                      itemCount: groups.length,
                      itemBuilder: (context, i) =>
                          _group(l10n, groups[i], shown[groups[i]]!),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _group(AppLocalizations l10n, String group, List<String> leaves) {
    final searching = _words.isNotEmpty;
    final open = searching || _open == group;
    final label = categoryLabel(l10n, group);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          key: Key('pickGroup-$group'),
          leading: Icon(categoryIcon(group)),
          title: Text(label),
          trailing: searching
              ? null
              : Icon(open ? Icons.expand_less : Icons.expand_more),
          onTap: searching
              ? () => Navigator.of(context).pop(group)
              : () => setState(() => _open = open ? null : group),
        ),
        if (open)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              0,
              AppSpacing.page,
              8,
            ),
            child: Wrap(
              spacing: 8,
              children: [
                for (final id in [group, ...leaves])
                  ChoiceChip(
                    key: Key('pickCategory-$id'),
                    label: Text(
                      id == group
                          ? l10n.categoryWholeGroup(label)
                          : categoryLabel(l10n, id),
                    ),
                    selected: widget.selected == id,
                    onSelected: (_) => Navigator.of(context).pop(id),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A form field that shows the chosen category and opens [CategoryPicker].
class CategoryField extends StatelessWidget {
  const CategoryField({
    required this.label,
    required this.category,
    required this.onChanged,
    this.errorText,
    super.key,
  });

  final String label;

  /// Empty until one is picked.
  final String category;
  final String? errorText;
  final ValueChanged<String> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await pickCategory(
      context,
      selected: category.isEmpty ? null : category,
    );
    if (picked != null && context.mounted) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => unawaited(_pick(context)),
      child: InputDecorator(
        isEmpty: category.isEmpty,
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          prefixIcon: Icon(categoryIcon(category)),
          suffixIcon: const Icon(Icons.expand_more),
        ),
        child: Text(
          category.isEmpty
              ? ''
              : categoryPathLabel(AppLocalizations.of(context), category),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ),
  );
}
