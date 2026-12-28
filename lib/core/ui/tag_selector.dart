import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/catalog/tags.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Tags to tick, never typed (scope 18.6): the groups that make sense for
/// [category], or all of them without one. With a [limit], a counter shows
/// and the other tags are greyed out once it is reached.
///
/// Ticked tags outside those groups (typed before the catalogue, or chosen
/// before the category changed) stay on top, ticked, until unticked.
class TagSelector extends StatefulWidget {
  const TagSelector({
    required this.category,
    required this.selected,
    required this.onChanged,
    this.limit,
    super.key,
  });

  final String? category;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;
  final int? limit;

  @override
  State<TagSelector> createState() => _TagSelectorState();
}

class _TagSelectorState extends State<TagSelector> {
  /// Tags shown outside the groups. One that is unticked stays, so a wrong
  /// tap can be undone.
  final Set<String> _others = {};

  @override
  void initState() {
    super.initState();
    _keepOthers();
  }

  @override
  void didUpdateWidget(TagSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.category != widget.category) _others.clear();
    _keepOthers();
  }

  void _keepOthers() {
    final offered = {
      for (final group in tagGroupsFor(widget.category)) ...group.tags,
    };
    _others.addAll(widget.selected.where((t) => !offered.contains(t)));
  }

  void _toggle(String tag, {required bool on}) => widget.onChanged([
    for (final t in widget.selected)
      if (t != tag) t,
    if (on) tag,
  ]);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final limit = widget.limit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.tagsTitle, style: text.titleMedium)),
            if (limit != null)
              Text(
                l10n.tagsCount(widget.selected.length),
                key: const Key('tagsCount'),
              ),
          ],
        ),
        if (_others.isNotEmpty) _chips(l10n, _others),
        for (final group in tagGroupsFor(widget.category)) ...[
          const SizedBox(height: 8),
          Text(tagGroupLabel(l10n, group), style: text.titleSmall),
          _chips(l10n, group.tags),
        ],
      ],
    );
  }

  Widget _chips(AppLocalizations l10n, Iterable<String> tags) {
    final limit = widget.limit;
    final full = limit != null && widget.selected.length >= limit;
    return Wrap(
      spacing: 6,
      children: [
        for (final tag in tags)
          _TagChip(
            key: Key('tag-$tag'),
            label: tagLabel(l10n, tag),
            ticked: widget.selected.contains(tag),
            onChanged: full && !widget.selected.contains(tag)
                ? null
                : (on) => _toggle(tag, on: on),
          ),
      ],
    );
  }
}

/// A chip with a box that is ticked when on.
class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.label,
    required this.ticked,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool ticked;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final chips = ChipTheme.of(context);
    final style = ticked ? chips.secondaryLabelStyle : chips.labelStyle;
    return FilterChip(
      avatar: Icon(
        ticked ? Icons.check_box : Icons.check_box_outline_blank,
        size: 18,
        color: style?.color,
      ),
      label: Text(label),
      labelStyle: style,
      selected: ticked,
      onSelected: onChanged,
    );
  }
}
