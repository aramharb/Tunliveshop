import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/profile/presentation/profile_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The user's delivery addresses: add, edit, delete, pick the default.
class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final addresses = ref.watch(myAddressesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.addressesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addAddress'),
        icon: const Icon(Icons.add),
        label: Text(l10n.addressAdd),
        onPressed: () => unawaited(context.push(AppRoutes.newAddress)),
      ),
      body: switch (addresses) {
        AsyncData(:final value) when value.isEmpty => Center(
          child: Text(l10n.addressesEmpty),
        ),
        AsyncData(:final value) => ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: [for (final a in value) _AddressTile(address: a)],
        ),
        AsyncError() => Center(child: Text(l10n.liveFailed)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _AddressTile extends ConsumerWidget {
  const _AddressTile({required this.address});

  final DeliveryAddress address;

  Future<void> _run(
    BuildContext context,
    Future<Result<void>> Function() action,
    String done,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final result = await action();
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => done,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(profileRepositoryProvider);
    final a = address;
    return ListTile(
      key: Key('address-${a.id}'),
      leading: Icon(a.isDefault ? Icons.star : Icons.place_outlined),
      title: Text([?a.label, a.recipientName].join(' · ')),
      subtitle: Text(
        '${a.street}, ${a.delegation}, ${a.governorate.label}\n'
        '${formatTunisianPhone(a.phone)}'
        '${a.isDefault ? ' · ${l10n.addressDefault}' : ''}',
      ),
      isThreeLine: true,
      onTap: () => unawaited(context.push(AppRoutes.editAddressFor(a.id))),
      trailing: PopupMenuButton<String>(
        key: Key('addressMenu-${a.id}'),
        onSelected: (choice) => unawaited(
          choice == 'default'
              ? _run(
                  context,
                  () =>
                      repo.setDefaultAddress(userId: a.userId, addressId: a.id),
                  l10n.saved,
                )
              : _run(
                  context,
                  () => repo.deleteAddress(userId: a.userId, addressId: a.id),
                  l10n.deleted,
                ),
        ),
        itemBuilder: (context) => [
          if (!a.isDefault)
            PopupMenuItem(
              value: 'default',
              child: Text(l10n.addressMakeDefault),
            ),
          PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
        ],
      ),
    );
  }
}
