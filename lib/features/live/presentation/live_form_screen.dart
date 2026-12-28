import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/catalog/tags.dart';
import 'package:souk_live/core/media/image_picker_service.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/category_picker.dart';
import 'package:souk_live/core/ui/form_check.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/core/ui/tag_selector.dart';
import 'package:souk_live/features/live/domain/live_plan.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/product_picker.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Prepares a live (scope 2.4): now or at a date, title, description,
/// category, tags, cover and the products to present, in order. With
/// [liveId] it edits or reschedules a live that has not started.
class LiveFormScreen extends ConsumerStatefulWidget {
  const LiveFormScreen({this.liveId, super.key});

  final String? liveId;

  @override
  ConsumerState<LiveFormScreen> createState() => _LiveFormScreenState();
}

class _LiveFormScreenState extends ConsumerState<LiveFormScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  String _category = Categories.clothes;
  List<String> _tags = const [];
  String? _cover;
  DateTime? _scheduledAt;
  List<String> _productIds = [];
  bool _repeatWeekly = false;
  LiveSession? _editing;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final id = widget.liveId;
    if (id != null) unawaited(_load(id));
  }

  Future<void> _load(String id) async {
    final live = await ref.read(liveRepositoryProvider).watchLive(id).first;
    if (live == null || !mounted) return;
    setState(() {
      _editing = live;
      _title.text = live.title;
      _description.text = live.description ?? '';
      _category = live.category;
      _tags = live.tags;
      _cover = live.thumbnailUrl;
      _scheduledAt = live.scheduledAt;
      _productIds = [...live.productIds];
      _repeatWeekly = live.repeatWeekly;
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickSchedule() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
      initialDate: _scheduledAt ?? now,
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt ?? now),
    );
    if (time == null || !mounted) return;
    setState(
      () => _scheduledAt = DateTime(
        day.year,
        day.month,
        day.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _pickProducts(List<SellerItem> all) async {
    final chosen = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ProductPicker(
        items: all.where((i) => i.status != ItemStatus.draft).toList()
          ..sort((a, b) => a.code.compareTo(b.code)),
        selected: _productIds,
      ),
    );
    if (chosen != null && mounted) setState(() => _productIds = chosen);
  }

  Future<void> _save() async {
    if (!checkForm(_form)) return;
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    final repo = ref.read(liveRepositoryProvider);
    final editing = _editing;
    final result = editing == null
        ? await repo.createLive(
            sellerId: user.id,
            title: _title.text,
            category: _category,
            description: _description.text,
            tags: _tags,
            coverUrl: _cover,
            scheduledAt: _scheduledAt,
            productIds: _productIds,
            repeatWeekly: _repeatWeekly,
          )
        : await repo.updateLive(
            callerId: user.id,
            live: editing.copyWith(
              title: _title.text,
              category: _category,
              description: _description.text,
              tags: _tags,
              thumbnailUrl: _cover,
              scheduledAt: _scheduledAt ?? DateTime.now(),
              productIds: _productIds,
              repeatWeekly: _repeatWeekly,
            ),
          );
    if (!mounted) return;
    setState(() => _saving = false);
    final l10n = AppLocalizations.of(context);
    switch (result) {
      case Ok(:final value):
        if (editing == null && _scheduledAt == null) {
          // "Now": straight to the last check before going live.
          context.pushReplacement(AppRoutes.prepareLiveFor(value.id));
        } else {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.saved)));
          context.pop();
        }
      case Err(:final failure):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider).value;
    final items = user == null
        ? const <SellerItem>[]
        : ref.watch(sellerItemsProvider(user.id)).value ?? const [];
    final byId = {for (final i in items) i.id: i};
    final when = _scheduledAt;
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing == null ? l10n.studioNewLive : l10n.liveEdit),
      ),
      body: Form(
        key: _form,
        // Not a lazy list: fields off screen must be checked on save too.
        child: SingleChildScrollView(
          key: const Key('liveForm'),
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('newLiveTitle'),
                controller: _title,
                decoration: InputDecoration(labelText: l10n.newLiveTitleLabel),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
              ),
              AppSpacing.fieldGap,
              TextFormField(
                controller: _description,
                decoration: InputDecoration(labelText: l10n.liveDescription),
                maxLines: 3,
                minLines: 1,
              ),
              AppSpacing.fieldGap,
              CategoryField(
                key: const Key('liveCategory'),
                label: l10n.newLiveCategoryLabel,
                category: _category,
                onChanged: (c) => setState(() => _category = c),
              ),
              AppSpacing.fieldGap,
              TagSelector(
                key: const Key('liveTags'),
                category: _category,
                selected: _tags,
                limit: maxTags,
                onChanged: (tags) => setState(() => _tags = tags),
              ),
              AppSpacing.fieldGap,
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundImage: photoImage(_cover),
                  child: _cover == null
                      ? const Icon(Icons.image_outlined)
                      : null,
                ),
                title: Text(l10n.liveCover),
                onTap: () async {
                  final path = await ref
                      .read(imagePickerServiceProvider)
                      .pick(fromCamera: false);
                  if (path != null && mounted) setState(() => _cover = path);
                },
              ),
              if (_editing == null) ...[
                AppSpacing.fieldGap,
                SegmentedButton<bool>(
                  key: const Key('liveWhen'),
                  segments: [
                    ButtonSegment(value: false, label: Text(l10n.liveNow)),
                    ButtonSegment(value: true, label: Text(l10n.liveLater)),
                  ],
                  selected: {when != null},
                  onSelectionChanged: (s) => s.first
                      ? unawaited(_pickSchedule())
                      : setState(() => _scheduledAt = null),
                ),
              ],
              if (when != null)
                ListTile(
                  key: const Key('liveScheduledAt'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event),
                  title: Text(DateFormat('dd/MM/yyyy HH:mm').format(when)),
                  trailing: Text(l10n.liveReschedule),
                  onTap: () => unawaited(_pickSchedule()),
                ),
              SwitchListTile(
                key: const Key('liveRepeatWeekly'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.liveRepeatWeekly),
                subtitle: Text(l10n.liveRepeatWeeklyHelp),
                value: _repeatWeekly,
                onChanged: (v) => setState(() => _repeatWeekly = v),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.liveProducts(_productIds.length),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                trailing: TextButton.icon(
                  key: const Key('liveChooseProducts'),
                  icon: const Icon(Icons.playlist_add),
                  label: Text(l10n.liveChooseProducts),
                  onPressed: () => unawaited(_pickProducts(items)),
                ),
              ),
              for (final (index, id) in _productIds.indexed)
                if (byId[id] case final item?)
                  ListTile(
                    key: Key('liveProduct-$id'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Text('${index + 1}.'),
                    title: Text(
                      '${formatProductCode(item.code)} · ${item.title}',
                    ),
                    subtitle: Text(formatMillimes(item.priceMillimes)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          key: Key('moveUp-$id'),
                          tooltip: l10n.liveMoveUp,
                          icon: const Icon(Icons.arrow_upward),
                          onPressed: index == 0
                              ? null
                              : () => setState(
                                  () => _productIds = moveProduct(
                                    _productIds,
                                    index,
                                    index - 1,
                                  ),
                                ),
                        ),
                        IconButton(
                          tooltip: l10n.delete,
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(
                            () => _productIds = [..._productIds]..remove(id),
                          ),
                        ),
                      ],
                    ),
                  ),
              AppSpacing.actionGap,
              FilledButton(
                key: const Key('newLiveCreate'),
                onPressed: _saving ? null : () => unawaited(_save()),
                child: Text(
                  _editing != null
                      ? l10n.save
                      : (when == null ? l10n.newLiveCreate : l10n.liveSchedule),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
