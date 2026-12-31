import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/ui/load_failed.dart';
import 'package:souk_live/features/admin/domain/admin.dart';
import 'package:souk_live/features/admin/presentation/admin_providers.dart';
import 'package:souk_live/features/score/domain/score.dart';
import 'package:souk_live/features/score/presentation/profile_figures.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The admin's list of buyers and sellers (scope 18.7), with search and
/// filters. Mock and dev builds only.
class AdminUsersScreen extends ConsumerWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final users = ref.watch(adminUsersProvider);
    final search = ref.watch(adminSearchProvider);
    final notifier = ref.read(adminSearchProvider.notifier);
    final rows = filterAdminUsers(
      users.value ?? const [],
      filter: search.filter,
      query: search.query,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: TextField(
              key: const Key('adminSearch'),
              onChanged: notifier.setQuery,
              decoration: InputDecoration(
                hintText: l10n.adminSearchHint,
                prefixIcon: const Icon(Icons.search),
                contentPadding: AppSpacing.hintField,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.page,
              vertical: 8,
            ),
            child: Wrap(
              spacing: 8,
              children: [
                for (final f in AdminFilter.values)
                  ChoiceChip(
                    key: Key('adminFilter-${f.name}'),
                    label: Text(switch (f) {
                      AdminFilter.all => l10n.categoryAll,
                      AdminFilter.buyers => l10n.adminFilterBuyers,
                      AdminFilter.sellers => l10n.adminFilterSellers,
                      AdminFilter.closed => l10n.adminFilterClosed,
                    }),
                    selected: search.filter == f,
                    onSelected: (_) => notifier.setFilter(f),
                  ),
              ],
            ),
          ),
          Expanded(
            child: users.hasError && !users.hasValue
                ? LoadFailed(
                    error: users.error,
                    busy: users.isLoading && !users.retrying,
                    onRetry: () => ref.invalidate(adminUsersProvider),
                  )
                : !users.hasValue
                ? const Center(child: CircularProgressIndicator())
                : rows.isEmpty
                ? Center(
                    child: Text(
                      l10n.adminNobody,
                      key: const Key('adminNobody'),
                    ),
                  )
                : ListView.builder(
                    itemCount: rows.length,
                    itemBuilder: (_, i) => _UserTile(row: rows[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile({required this.row});

  final AdminUserRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = row.user;
    final score = row.score;
    return ListTile(
      key: Key('adminUser-${user.id}'),
      leading: Icon(
        score.closed
            ? Icons.lock_outline
            : user.isSeller
            ? Icons.storefront_outlined
            : Icons.person_outline,
      ),
      title: Text(user.displayName),
      subtitle: Text(
        [
          if (user.username != null) '@${user.username}',
          if (user.isSeller)
            l10n.scoreSeller(formatSellerPoints(score.sellerPoints))
          else
            l10n.scoreBuyer(leftToRight(l10n, '${score.buyerScore}')),
          if (score.closed) l10n.sellerClosedBadge,
          if (row.openReports > 0) l10n.adminOpenReports(row.openReports),
        ].join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => unawaited(context.push(AppRoutes.adminUserFor(user.id))),
    );
  }
}
