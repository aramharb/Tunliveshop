import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/media/image_picker_service.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/orders/domain/order_request.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/shop/domain/shop.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The seller sets up their shop (scope 2.2): identity, location, delivery
/// fees per governorate and policies.
class ShopEditScreen extends ConsumerStatefulWidget {
  const ShopEditScreen({super.key});

  @override
  ConsumerState<ShopEditScreen> createState() => _ShopEditScreenState();
}

class _ShopEditScreenState extends ConsumerState<ShopEditScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _defaultFee = TextEditingController();
  final _freeFrom = TextEditingController();
  int _returnDays = defaultReturnWindowDays;
  int? _deliveryDays;
  final _deliveryPolicy = TextEditingController();
  final _returnPolicy = TextEditingController();
  final _exchangePolicy = TextEditingController();
  final Map<Governorate, TextEditingController> _fees = {
    for (final g in Governorate.values) g: TextEditingController(),
  };
  final Set<String> _categories = {};
  final Set<ItemCondition> _conditions = {};
  Governorate? _governorate;
  String? _logo;
  String? _cover;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authRepositoryProvider).currentUser;
    _name.text = user?.displayName ?? '';
    _defaultFee.text = millimesToInput(
      const Shop(sellerId: '', name: '').defaultDeliveryFeeMillimes,
    );
    if (user != null) {
      unawaited(_load(ref.read(shopRepositoryProvider).watchShop(user.id)));
    }
  }

  Future<void> _load(Stream<Shop?> stream) async {
    final shop = await stream.first;
    if (shop == null || !mounted) return;
    setState(() {
      _name.text = shop.name;
      _description.text = shop.description ?? '';
      _phone.text = shop.contactPhone?.replaceFirst('+216', '') ?? '';
      _city.text = shop.city ?? '';
      _defaultFee.text = millimesToInput(shop.defaultDeliveryFeeMillimes);
      _freeFrom.text = shop.freeDeliveryFromMillimes == null
          ? ''
          : millimesToInput(shop.freeDeliveryFromMillimes!);
      _deliveryPolicy.text = shop.deliveryPolicy ?? '';
      _returnPolicy.text = shop.returnPolicy ?? '';
      _returnDays = shop.returnWindowDays;
      _deliveryDays = shop.deliveryDays;
      _exchangePolicy.text = shop.exchangePolicy ?? '';
      for (final MapEntry(:key, :value) in shop.deliveryFees.entries) {
        _fees[key]!.text = millimesToInput(value);
      }
      _categories
        ..clear()
        ..addAll(shop.categories);
      _conditions
        ..clear()
        ..addAll(shop.conditions);
      _governorate = shop.governorate;
      _logo = shop.logoUrl;
      _cover = shop.coverUrl;
    });
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _description,
      _phone,
      _city,
      _defaultFee,
      _freeFrom,
      _deliveryPolicy,
      _returnPolicy,
      _exchangePolicy,
      ..._fees.values,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick({required bool logo}) async {
    final path = await ref
        .read(imagePickerServiceProvider)
        .pick(fromCamera: false);
    if (path == null || !mounted) return;
    setState(() => logo ? _logo = path : _cover = path);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    final shop = Shop(
      sellerId: user.id,
      name: _name.text,
      description: _description.text,
      logoUrl: _logo,
      coverUrl: _cover,
      categories: Categories.groups.where(_categories.contains).toList(),
      conditions: ItemCondition.values.where(_conditions.contains).toList(),
      contactPhone: _phone.text,
      governorate: _governorate,
      city: _city.text,
      defaultDeliveryFeeMillimes: parseDinars(_defaultFee.text)!,
      freeDeliveryFromMillimes: _freeFrom.text.trim().isEmpty
          ? null
          : parseDinars(_freeFrom.text),
      deliveryFees: {
        for (final MapEntry(:key, :value) in _fees.entries)
          if (value.text.trim().isNotEmpty) key: parseDinars(value.text)!,
      },
      deliveryPolicy: _deliveryPolicy.text,
      returnPolicy: _returnPolicy.text,
      returnWindowDays: _returnDays,
      deliveryDays: _deliveryDays,
      exchangePolicy: _exchangePolicy.text,
    );
    final result = await ref
        .read(shopRepositoryProvider)
        .saveShop(callerId: user.id, shop: shop);
    if (!mounted) return;
    setState(() => _saving = false);
    final l10n = AppLocalizations.of(context);
    switch (result) {
      case Ok():
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.saved)));
        context.pop();
      case Err(:final failure):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? fee(String? v, {required bool optional}) {
      final value = (v ?? '').trim();
      if (value.isEmpty) return optional ? null : l10n.fieldRequired;
      final m = parseDinars(value);
      return m == null || m > maxDeliveryFeeMillimes
          ? l10n.ruleInvalidFee
          : null;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.shopEditTitle)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundImage: photoImage(_logo),
                  child: _logo == null
                      ? const Icon(Icons.storefront_outlined)
                      : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Wrap(
                    children: [
                      TextButton(
                        onPressed: () => unawaited(_pick(logo: true)),
                        child: Text(l10n.shopPickLogo),
                      ),
                      TextButton(
                        onPressed: () => unawaited(_pick(logo: false)),
                        child: Text(l10n.shopPickCover),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('shopName'),
              controller: _name,
              decoration: InputDecoration(labelText: l10n.shopName),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
            ),
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('shopDescription'),
              controller: _description,
              decoration: InputDecoration(labelText: l10n.shopDescription),
              maxLines: 3,
            ),
            AppSpacing.fieldGap,
            Text(l10n.shopCategories),
            Wrap(
              spacing: 6,
              children: [
                for (final c in Categories.groups)
                  FilterChip(
                    key: Key('shopCategory-$c'),
                    label: Text(categoryLabel(l10n, c)),
                    selected: _categories.contains(c),
                    onSelected: (on) => setState(
                      () => on ? _categories.add(c) : _categories.remove(c),
                    ),
                  ),
              ],
            ),
            AppSpacing.fieldGap,
            Text(l10n.shopConditions),
            Wrap(
              spacing: 6,
              children: [
                for (final c in ItemCondition.values)
                  FilterChip(
                    key: Key('shopCondition-${c.name}'),
                    label: Text(conditionLabel(l10n, c)),
                    selected: _conditions.contains(c),
                    onSelected: (on) => setState(
                      () => on ? _conditions.add(c) : _conditions.remove(c),
                    ),
                  ),
              ],
            ),
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('shopPhone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.shopPhone,
                prefixText: '+216 ',
              ),
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty) return null;
                return normalizeTunisianPhone(value) == null
                    ? l10n.ruleInvalidPhone
                    : null;
              },
            ),
            AppSpacing.fieldGap,
            DropdownButtonFormField<Governorate>(
              initialValue: _governorate,
              decoration: InputDecoration(labelText: l10n.addressGovernorate),
              items: [
                for (final g in Governorate.values)
                  DropdownMenuItem(value: g, child: Text(g.label)),
              ],
              onChanged: (g) => setState(() => _governorate = g),
            ),
            AppSpacing.fieldGap,
            TextFormField(
              controller: _city,
              decoration: InputDecoration(labelText: l10n.shopCity),
            ),
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('shopDefaultFee'),
              controller: _defaultFee,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.shopDefaultFee,
                suffixText: 'DT',
              ),
              validator: (v) => fee(v, optional: false),
            ),
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('shopFreeDeliveryFrom'),
              controller: _freeFrom,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.shopFreeDeliveryFrom,
                helperText: l10n.shopFreeDeliveryFromHelp,
                suffixText: 'DT',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final m = parseDinars(v);
                return m == null || m < 1 || m > maxFreeDeliveryFromMillimes
                    ? l10n.shopFreeDeliveryInvalid
                    : null;
              },
            ),
            AppSpacing.fieldGap,
            DropdownButtonFormField<int>(
              key: const Key('shopReturnWindow'),
              initialValue: _returnDays,
              decoration: InputDecoration(
                labelText: l10n.shopReturnWindow,
                helperText: l10n.shopReturnWindowHelp,
                helperMaxLines: 3,
              ),
              items: [
                for (final d in {
                  0,
                  3,
                  7,
                  10,
                  14,
                  30,
                  _returnDays,
                }.toList()..sort())
                  DropdownMenuItem(value: d, child: Text('$d')),
              ],
              onChanged: (v) => setState(() => _returnDays = v ?? _returnDays),
            ),
            AppSpacing.fieldGap,
            DropdownButtonFormField<int?>(
              key: const Key('shopDeliveryDays'),
              initialValue: _deliveryDays,
              decoration: InputDecoration(
                labelText: l10n.shopDeliveryDays,
                helperText: l10n.shopDeliveryDaysHelp,
                helperMaxLines: 2,
              ),
              items: [
                DropdownMenuItem(child: Text(l10n.shopDeliveryDaysUnset)),
                for (var d = 1; d <= maxDeliveryDays; d++)
                  DropdownMenuItem(
                    key: Key('shopDeliveryDays-$d'),
                    value: d,
                    child: Text(l10n.deliveryDaysShort(d)),
                  ),
              ],
              onChanged: (v) => setState(() => _deliveryDays = v),
            ),
            AppSpacing.fieldGap,
            ExpansionTile(
              key: const Key('shopFeesPerGovernorate'),
              tilePadding: EdgeInsets.zero,
              title: Text(l10n.shopFeesPerGovernorate),
              subtitle: Text(l10n.shopFeesPerGovernorateHelp),
              children: [
                for (final g in Governorate.values) ...[
                  if (g != Governorate.values.first) AppSpacing.fieldGap,
                  TextFormField(
                    key: Key('shopFee-${g.name}'),
                    controller: _fees[g],
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: g.label,
                      suffixText: 'DT',
                    ),
                    validator: (v) => fee(v, optional: true),
                  ),
                ],
              ],
            ),
            for (final (key, controller, label) in [
              ('shopDeliveryPolicy', _deliveryPolicy, l10n.shopDeliveryPolicy),
              ('shopReturnPolicy', _returnPolicy, l10n.shopReturnPolicy),
              ('shopExchangePolicy', _exchangePolicy, l10n.shopExchangePolicy),
            ]) ...[
              AppSpacing.fieldGap,
              TextFormField(
                key: Key(key),
                controller: controller,
                decoration: InputDecoration(labelText: label),
                maxLines: 3,
                minLines: 1,
              ),
            ],
            AppSpacing.actionGap,
            FilledButton(
              key: const Key('saveShop'),
              onPressed: _saving ? null : () => unawaited(_save()),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
