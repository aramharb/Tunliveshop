import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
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
import 'package:souk_live/features/discovery/presentation/market_view_model.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Creates a product, or edits the one with [itemId] (scope 2.3). "Save as
/// draft" needs only a title; "Save" needs a category, a price and a quantity.
///
/// For the mini boutique of a buyer who is not a seller (ADR 0022) there is no
/// selling method, no "live only" and no draft; the category starts empty and
/// the governorate is asked, since they have no shop.
class ItemFormScreen extends ConsumerStatefulWidget {
  const ItemFormScreen({this.itemId, super.key});

  final String? itemId;

  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends ConsumerState<ItemFormScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _size = TextEditingController();
  final _color = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController(text: '1');

  /// Read once: the fields do not change under someone filling the form.
  late final bool _boutique;
  late String _category;
  Governorate? _governorate;
  List<String> _tags = const [];
  SellingMethod _method = SellingMethod.fixedPrice;
  ItemCondition? _condition;
  bool _liveOnly = false;
  List<String> _photos = [];
  SellerItem? _editing;

  /// The stock the form shows as saved; a sale can change it meanwhile.
  int? _loadedStock;
  bool _saving = false;
  bool _asDraft = false;

  @override
  void initState() {
    super.initState();
    _boutique =
        !(ref.read(authRepositoryProvider).currentUser?.isSeller ?? false);
    _category = _boutique ? '' : Categories.clothes;
    final id = widget.itemId;
    if (id != null) unawaited(_load(id));
  }

  Future<void> _load(String id) async {
    final item = await ref.read(itemRepositoryProvider).getItem(id);
    if (item == null || !mounted) return;
    setState(() {
      _editing = item;
      _title.text = item.title;
      _description.text = item.description ?? '';
      _size.text = item.size ?? '';
      _color.text = item.color ?? '';
      _price.text = item.priceMillimes == 0
          ? ''
          : millimesToInput(item.priceMillimes);
      _stock.text = '${item.stock}';
      _loadedStock = item.stock;
      _category = item.category;
      _tags = item.tags;
      _method = item.sellingMethod;
      _condition = item.condition;
      _liveOnly = item.liveOnly;
      _governorate = item.governorate;
      _photos = [...item.photoUrls];
    });
  }

  @override
  void dispose() {
    for (final c in [_title, _description, _size, _color, _price, _stock]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _addPhoto({required bool fromCamera}) async {
    final path = await ref
        .read(imagePickerServiceProvider)
        .pick(fromCamera: fromCamera);
    if (path != null && mounted) setState(() => _photos = [..._photos, path]);
  }

  Future<void> _save({required bool draft}) async {
    setState(() => _asDraft = draft);
    if (!checkForm(_form)) return;
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    final status = draft
        ? ItemStatus.draft
        : (_editing?.status == ItemStatus.inactive
              ? ItemStatus.inactive
              : ItemStatus.active);
    final item = SellerItem(
      id: _editing?.id ?? const Uuid().v4(),
      sellerId: user.id,
      code: _editing?.code ?? 0,
      title: _title.text,
      description: _description.text,
      category: _category,
      tags: _tags,
      priceMillimes: parseDinars(_price.text) ?? 0,
      stock: int.tryParse(_stock.text.trim()) ?? 0,
      sellingMethod: _boutique ? SellingMethod.fixedPrice : _method,
      status: status,
      size: _size.text,
      color: _color.text,
      condition: _condition,
      photoUrls: _photos,
      liveOnly: !_boutique && _liveOnly,
      governorate: _boutique
          ? _governorate ?? ref.read(buyerGovernorateProvider)
          : _governorate,
    );
    final result = await ref
        .read(itemRepositoryProvider)
        .saveItem(item, loadedStock: _loadedStock);
    if (!mounted) return;
    setState(() => _saving = false);
    final l10n = AppLocalizations.of(context);
    switch (result) {
      case Ok(:final value):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.itemSaved(formatProductCode(value.code))),
          ),
        );
        // The new product's id, for screens that add it somewhere (live shop).
        context.pop(value.id);
      case Err(:final failure):
        if (failure case StockChangedFailure(:final stock)) {
          setState(() {
            _loadedStock = stock;
            _stock.text = '$stock';
          });
        }
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final editing = _editing;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          editing == null
              ? (_boutique ? l10n.miniShopSellTile : l10n.inventoryNewItem)
              : '${formatProductCode(editing.code)} · ${l10n.itemEdit}',
        ),
      ),
      body: Form(
        key: _form,
        // Not a lazy list: fields off screen must be checked on save too.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 88,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final (i, p) in _photos.indexed)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: InputChip(
                          avatar: CircleAvatar(backgroundImage: photoImage(p)),
                          label: Text('${i + 1}'),
                          onDeleted: () => setState(
                            () => _photos = [..._photos]..removeAt(i),
                          ),
                        ),
                      ),
                    IconButton(
                      tooltip: l10n.profilePhotoGallery,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      onPressed: () => unawaited(_addPhoto(fromCamera: false)),
                    ),
                    IconButton(
                      tooltip: l10n.profilePhotoCamera,
                      icon: const Icon(Icons.photo_camera_outlined),
                      onPressed: () => unawaited(_addPhoto(fromCamera: true)),
                    ),
                  ],
                ),
              ),
              AppSpacing.fieldGap,
              TextFormField(
                key: const Key('itemTitle'),
                controller: _title,
                decoration: InputDecoration(labelText: l10n.itemTitle),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
              ),
              AppSpacing.fieldGap,
              if (!_boutique) ...[
                SegmentedButton<SellingMethod>(
                  key: const Key('itemMethod'),
                  segments: [
                    for (final m in SellingMethod.values)
                      ButtonSegment(
                        value: m,
                        label: Text(sellingMethodLabel(l10n, m)),
                      ),
                  ],
                  selected: {_method},
                  onSelectionChanged: (s) => setState(() => _method = s.first),
                ),
                AppSpacing.fieldGap,
              ],
              TextFormField(
                key: const Key('itemPrice'),
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: !_boutique && _method == SellingMethod.auction
                      ? l10n.itemStartPrice
                      : l10n.itemPrice,
                  suffixText: 'DT',
                ),
                validator: (v) {
                  final value = (v ?? '').trim();
                  if (value.isEmpty) {
                    return _asDraft ? null : l10n.fieldRequired;
                  }
                  final m = parseDinars(value);
                  if (m == null || (!_asDraft && m == 0)) {
                    return l10n.ruleInvalidItem;
                  }
                  return null;
                },
              ),
              AppSpacing.fieldGap,
              TextFormField(
                key: const Key('itemStock'),
                controller: _stock,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l10n.itemQuantity),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  return n == null || n < 0 ? l10n.ruleInvalidItem : null;
                },
              ),
              AppSpacing.fieldGap,
              FormField<String>(
                validator: (_) => _boutique && _category.isEmpty
                    ? l10n.miniShopCategoryRequired
                    : null,
                builder: (field) => CategoryField(
                  key: const Key('itemCategory'),
                  label: l10n.itemCategory,
                  category: _category,
                  errorText: field.errorText,
                  onChanged: (c) {
                    setState(() => _category = c);
                    if (field.hasError) field.validate();
                  },
                ),
              ),
              AppSpacing.fieldGap,
              if (_boutique) ...[
                DropdownButtonFormField<Governorate>(
                  key: const Key('itemGovernorate'),
                  // The buyer's own, until they choose another.
                  initialValue:
                      _governorate ?? ref.watch(buyerGovernorateProvider),
                  decoration: InputDecoration(
                    labelText: l10n.addressGovernorate,
                  ),
                  items: [
                    for (final g in Governorate.values)
                      DropdownMenuItem(value: g, child: Text(g.label)),
                  ],
                  onChanged: (g) => setState(() => _governorate = g),
                  validator: (g) => g == null ? l10n.fieldRequired : null,
                ),
                AppSpacing.fieldGap,
              ],
              TagSelector(
                key: const Key('itemTags'),
                category: _category.isEmpty ? null : _category,
                selected: _tags,
                limit: maxTags,
                onChanged: (tags) => setState(() => _tags = tags),
              ),
              AppSpacing.fieldGap,
              Wrap(
                spacing: 6,
                children: [
                  for (final c in ItemCondition.values)
                    ChoiceChip(
                      key: Key('condition-${c.name}'),
                      label: Text(conditionLabel(l10n, c)),
                      selected: _condition == c,
                      onSelected: (on) =>
                          setState(() => _condition = on ? c : null),
                    ),
                ],
              ),
              AppSpacing.fieldGap,
              TextFormField(
                controller: _size,
                decoration: InputDecoration(labelText: l10n.itemSize),
              ),
              AppSpacing.fieldGap,
              TextFormField(
                controller: _color,
                decoration: InputDecoration(labelText: l10n.itemColor),
              ),
              AppSpacing.fieldGap,
              TextFormField(
                key: const Key('itemDescription'),
                controller: _description,
                decoration: InputDecoration(labelText: l10n.itemDescription),
                maxLines: 3,
                minLines: 1,
              ),
              if (!_boutique) ...[
                AppSpacing.fieldGap,
                SwitchListTile(
                  key: const Key('itemLiveOnly'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.itemLiveOnly),
                  subtitle: Text(l10n.itemLiveOnlyHelp),
                  value: _liveOnly,
                  onChanged: (v) => setState(() => _liveOnly = v),
                ),
              ],
              AppSpacing.actionGap,
              Row(
                spacing: 12,
                children: [
                  if (!_boutique)
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('saveItemDraft'),
                        onPressed: _saving
                            ? null
                            : () => unawaited(_save(draft: true)),
                        child: Text(l10n.itemSaveDraft),
                      ),
                    ),
                  Expanded(
                    child: FilledButton(
                      key: const Key('saveItem'),
                      onPressed: _saving
                          ? null
                          : () => unawaited(_save(draft: false)),
                      child: Text(l10n.save),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
