import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/profile/presentation/profile_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Adds a delivery address, or edits the one with [addressId].
class AddressFormScreen extends ConsumerStatefulWidget {
  const AddressFormScreen({this.addressId, super.key});

  final String? addressId;

  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  final _form = GlobalKey<FormState>();
  final _label = TextEditingController();
  final _recipient = TextEditingController();
  final _phone = TextEditingController();
  final _secondPhone = TextEditingController();
  final _delegation = TextEditingController();
  final _street = TextEditingController();
  final _instructions = TextEditingController();
  Governorate? _governorate;
  bool _isDefault = false;
  bool _saving = false;
  DeliveryAddress? _editing;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authRepositoryProvider).currentUser;
    final existing = widget.addressId == null
        ? null
        : ref
              .read(myAddressesProvider)
              .value
              ?.where((a) => a.id == widget.addressId)
              .firstOrNull;
    _editing = existing;
    if (existing != null) {
      _label.text = existing.label ?? '';
      _recipient.text = existing.recipientName;
      _phone.text = existing.phone.replaceFirst('+216', '');
      _secondPhone.text = existing.secondPhone?.replaceFirst('+216', '') ?? '';
      _delegation.text = existing.delegation;
      _street.text = existing.street;
      _instructions.text = existing.instructions ?? '';
      _governorate = existing.governorate;
      _isDefault = existing.isDefault;
    } else {
      _recipient.text = user?.displayName ?? '';
      _phone.text = user?.phone?.replaceFirst('+216', '') ?? '';
    }
  }

  @override
  void dispose() {
    for (final c in [
      _label,
      _recipient,
      _phone,
      _secondPhone,
      _delegation,
      _street,
      _instructions,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    final address = DeliveryAddress(
      id: _editing?.id ?? const Uuid().v4(),
      userId: user.id,
      label: _label.text,
      recipientName: _recipient.text,
      phone: _phone.text,
      secondPhone: _secondPhone.text,
      governorate: _governorate!,
      delegation: _delegation.text,
      street: _street.text,
      instructions: _instructions.text,
      isDefault: _isDefault,
    );
    final result = await ref
        .read(profileRepositoryProvider)
        .saveAddress(address);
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
    String? required(String? v) =>
        (v ?? '').trim().isEmpty ? l10n.fieldRequired : null;
    String? phone(String? v, {required bool optional}) {
      final value = (v ?? '').trim();
      if (value.isEmpty) return optional ? null : l10n.fieldRequired;
      return normalizeTunisianPhone(value) == null
          ? l10n.ruleInvalidPhone
          : null;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing == null ? l10n.addressAdd : l10n.addressEdit),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            TextFormField(
              key: const Key('addressLabel'),
              controller: _label,
              decoration: InputDecoration(labelText: l10n.addressLabel),
            ),
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('addressRecipient'),
              controller: _recipient,
              decoration: InputDecoration(labelText: l10n.addressRecipient),
              validator: required,
            ),
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('addressPhone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.addressPhone,
                prefixText: '+216 ',
                hintText: l10n.profilePhoneHint,
              ),
              validator: (v) => phone(v, optional: false),
            ),
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('addressSecondPhone'),
              controller: _secondPhone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.addressSecondPhone,
                prefixText: '+216 ',
              ),
              validator: (v) => phone(v, optional: true),
            ),
            AppSpacing.fieldGap,
            DropdownButtonFormField<Governorate>(
              key: const Key('addressGovernorate'),
              initialValue: _governorate,
              decoration: InputDecoration(labelText: l10n.addressGovernorate),
              items: [
                for (final g in Governorate.values)
                  DropdownMenuItem(value: g, child: Text(g.label)),
              ],
              onChanged: (g) => setState(() => _governorate = g),
              validator: (g) => g == null ? l10n.fieldRequired : null,
            ),
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('addressDelegation'),
              controller: _delegation,
              decoration: InputDecoration(labelText: l10n.addressDelegation),
              validator: required,
            ),
            AppSpacing.fieldGap,
            TextFormField(
              key: const Key('addressStreet'),
              controller: _street,
              decoration: InputDecoration(labelText: l10n.addressStreet),
              validator: required,
            ),
            AppSpacing.fieldGap,
            TextFormField(
              controller: _instructions,
              decoration: InputDecoration(labelText: l10n.addressInstructions),
              maxLines: 2,
            ),
            AppSpacing.fieldGap,
            SwitchListTile(
              key: const Key('addressDefaultSwitch'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.addressDefault),
              value: _isDefault,
              onChanged: (v) => setState(() => _isDefault = v),
            ),
            AppSpacing.actionGap,
            FilledButton(
              key: const Key('saveAddress'),
              onPressed: _saving ? null : () => unawaited(_save()),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
