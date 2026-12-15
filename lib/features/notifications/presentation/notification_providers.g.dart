// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in person's notifications, newest first (P2-10).

@ProviderFor(myNotifications)
final myNotificationsProvider = MyNotificationsProvider._();

/// The signed-in person's notifications, newest first (P2-10).

final class MyNotificationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AppNotification>>,
          List<AppNotification>,
          Stream<List<AppNotification>>
        >
    with
        $FutureModifier<List<AppNotification>>,
        $StreamProvider<List<AppNotification>> {
  /// The signed-in person's notifications, newest first (P2-10).
  MyNotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myNotificationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myNotificationsHash();

  @$internal
  @override
  $StreamProviderElement<List<AppNotification>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<AppNotification>> create(Ref ref) {
    return myNotifications(ref);
  }
}

String _$myNotificationsHash() => r'503a23cba009c110f2d99f2fcfec6454b6105e40';

/// How many are still unread, for the profile badge.

@ProviderFor(unreadNotificationCount)
final unreadNotificationCountProvider = UnreadNotificationCountProvider._();

/// How many are still unread, for the profile badge.

final class UnreadNotificationCountProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// How many are still unread, for the profile badge.
  UnreadNotificationCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadNotificationCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadNotificationCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadNotificationCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadNotificationCountHash() =>
    r'c3a7aa8dc35d870ec211c5efc2e175f61d8ce1b4';

/// What the signed-in person wants to hear about.

@ProviderFor(myNotificationPrefs)
final myNotificationPrefsProvider = MyNotificationPrefsProvider._();

/// What the signed-in person wants to hear about.

final class MyNotificationPrefsProvider
    extends
        $FunctionalProvider<
          AsyncValue<NotificationPrefs>,
          NotificationPrefs,
          Stream<NotificationPrefs>
        >
    with
        $FutureModifier<NotificationPrefs>,
        $StreamProvider<NotificationPrefs> {
  /// What the signed-in person wants to hear about.
  MyNotificationPrefsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myNotificationPrefsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myNotificationPrefsHash();

  @$internal
  @override
  $StreamProviderElement<NotificationPrefs> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<NotificationPrefs> create(Ref ref) {
    return myNotificationPrefs(ref);
  }
}

String _$myNotificationPrefsHash() =>
    r'f13c4f7463613ed6ed905bd91999ace5be318ef6';
