// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every buyer and seller, for the signed-in admin.

@ProviderFor(adminUsers)
final adminUsersProvider = AdminUsersProvider._();

/// Every buyer and seller, for the signed-in admin.

final class AdminUsersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AdminUserRow>>,
          List<AdminUserRow>,
          Stream<List<AdminUserRow>>
        >
    with
        $FutureModifier<List<AdminUserRow>>,
        $StreamProvider<List<AdminUserRow>> {
  /// Every buyer and seller, for the signed-in admin.
  AdminUsersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminUsersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminUsersHash();

  @$internal
  @override
  $StreamProviderElement<List<AdminUserRow>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<AdminUserRow>> create(Ref ref) {
    return adminUsers(ref);
  }
}

String _$adminUsersHash() => r'fe8af277340e584b5b12ad9a3b877bd0e08892c4';

@ProviderFor(adminUser)
final adminUserProvider = AdminUserFamily._();

final class AdminUserProvider
    extends
        $FunctionalProvider<
          AsyncValue<AdminUserDetail?>,
          AdminUserDetail?,
          Stream<AdminUserDetail?>
        >
    with $FutureModifier<AdminUserDetail?>, $StreamProvider<AdminUserDetail?> {
  AdminUserProvider._({
    required AdminUserFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'adminUserProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$adminUserHash();

  @override
  String toString() {
    return r'adminUserProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<AdminUserDetail?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<AdminUserDetail?> create(Ref ref) {
    final argument = this.argument as String;
    return adminUser(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AdminUserProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$adminUserHash() => r'6fec860dad3b070fe205f8579b14924462511544';

final class AdminUserFamily extends $Family
    with $FunctionalFamilyOverride<Stream<AdminUserDetail?>, String> {
  AdminUserFamily._()
    : super(
        retry: null,
        name: r'adminUserProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AdminUserProvider call(String userId) =>
      AdminUserProvider._(argument: userId, from: this);

  @override
  String toString() => r'adminUserProvider';
}

/// What the admin typed and picked above the list.

@ProviderFor(AdminSearch)
final adminSearchProvider = AdminSearchProvider._();

/// What the admin typed and picked above the list.
final class AdminSearchProvider
    extends
        $NotifierProvider<AdminSearch, ({AdminFilter filter, String query})> {
  /// What the admin typed and picked above the list.
  AdminSearchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adminSearchProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adminSearchHash();

  @$internal
  @override
  AdminSearch create() => AdminSearch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({AdminFilter filter, String query}) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<({AdminFilter filter, String query})>(value),
    );
  }
}

String _$adminSearchHash() => r'5520e828fb2fbc85b889da791e7d32c81597e70f';

/// What the admin typed and picked above the list.

abstract class _$AdminSearch
    extends $Notifier<({AdminFilter filter, String query})> {
  ({AdminFilter filter, String query}) build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              ({AdminFilter filter, String query}),
              ({AdminFilter filter, String query})
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                ({AdminFilter filter, String query}),
                ({AdminFilter filter, String query})
              >,
              ({AdminFilter filter, String query}),
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
