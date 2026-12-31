import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/admin/domain/admin.dart';

part 'admin_providers.g.dart';

/// Every buyer and seller, for the signed-in admin.
@riverpod
Stream<List<AdminUserRow>> adminUsers(Ref ref) {
  final me = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (me == null) return Stream.value(const []);
  return ref.watch(adminRepositoryProvider).watchUsers(adminId: me);
}

@riverpod
Stream<AdminUserDetail?> adminUser(Ref ref, String userId) {
  final me = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (me == null) return Stream.value(null);
  return ref
      .watch(adminRepositoryProvider)
      .watchUser(adminId: me, userId: userId);
}

/// What the admin typed and picked above the list.
@riverpod
class AdminSearch extends _$AdminSearch {
  @override
  ({AdminFilter filter, String query}) build() =>
      (filter: AdminFilter.all, query: '');

  void setFilter(AdminFilter filter) =>
      state = (filter: filter, query: state.query);

  void setQuery(String query) => state = (filter: state.filter, query: query);
}
