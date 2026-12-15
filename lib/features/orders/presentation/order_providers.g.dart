// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in buyer's order in one live, with its running total.

@ProviderFor(myOrderInLive)
final myOrderInLiveProvider = MyOrderInLiveFamily._();

/// The signed-in buyer's order in one live, with its running total.

final class MyOrderInLiveProvider
    extends
        $FunctionalProvider<
          AsyncValue<OrderSummary?>,
          OrderSummary?,
          Stream<OrderSummary?>
        >
    with $FutureModifier<OrderSummary?>, $StreamProvider<OrderSummary?> {
  /// The signed-in buyer's order in one live, with its running total.
  MyOrderInLiveProvider._({
    required MyOrderInLiveFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'myOrderInLiveProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myOrderInLiveHash();

  @override
  String toString() {
    return r'myOrderInLiveProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<OrderSummary?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<OrderSummary?> create(Ref ref) {
    final argument = this.argument as String;
    return myOrderInLive(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MyOrderInLiveProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myOrderInLiveHash() => r'8c404490ff455a2945de9e6f93067b50a448754a';

/// The signed-in buyer's order in one live, with its running total.

final class MyOrderInLiveFamily extends $Family
    with $FunctionalFamilyOverride<Stream<OrderSummary?>, String> {
  MyOrderInLiveFamily._()
    : super(
        retry: null,
        name: r'myOrderInLiveProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The signed-in buyer's order in one live, with its running total.

  MyOrderInLiveProvider call(String liveId) =>
      MyOrderInLiveProvider._(argument: liveId, from: this);

  @override
  String toString() => r'myOrderInLiveProvider';
}

/// The signed-in seller's orders, newest first.

@ProviderFor(sellerOrders)
final sellerOrdersProvider = SellerOrdersProvider._();

/// The signed-in seller's orders, newest first.

final class SellerOrdersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<OrderSummary>>,
          List<OrderSummary>,
          Stream<List<OrderSummary>>
        >
    with
        $FutureModifier<List<OrderSummary>>,
        $StreamProvider<List<OrderSummary>> {
  /// The signed-in seller's orders, newest first.
  SellerOrdersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sellerOrdersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sellerOrdersHash();

  @$internal
  @override
  $StreamProviderElement<List<OrderSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<OrderSummary>> create(Ref ref) {
    return sellerOrders(ref);
  }
}

String _$sellerOrdersHash() => r'22e2755f6f5cbd8bfe9f3fb438310479354c6cc8';

/// One order of the signed-in person (buyer or seller).

@ProviderFor(order)
final orderProvider = OrderFamily._();

/// One order of the signed-in person (buyer or seller).

final class OrderProvider
    extends
        $FunctionalProvider<
          AsyncValue<OrderSummary?>,
          OrderSummary?,
          Stream<OrderSummary?>
        >
    with $FutureModifier<OrderSummary?>, $StreamProvider<OrderSummary?> {
  /// One order of the signed-in person (buyer or seller).
  OrderProvider._({
    required OrderFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'orderProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$orderHash();

  @override
  String toString() {
    return r'orderProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<OrderSummary?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<OrderSummary?> create(Ref ref) {
    final argument = this.argument as String;
    return order(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is OrderProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$orderHash() => r'0111ab5b9b01258dae838c2b02b552abf07b97e4';

/// One order of the signed-in person (buyer or seller).

final class OrderFamily extends $Family
    with $FunctionalFamilyOverride<Stream<OrderSummary?>, String> {
  OrderFamily._()
    : super(
        retry: null,
        name: r'orderProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One order of the signed-in person (buyer or seller).

  OrderProvider call(String orderId) =>
      OrderProvider._(argument: orderId, from: this);

  @override
  String toString() => r'orderProvider';
}

/// The signed-in buyer's orders, newest first.

@ProviderFor(buyerOrders)
final buyerOrdersProvider = BuyerOrdersProvider._();

/// The signed-in buyer's orders, newest first.

final class BuyerOrdersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<OrderSummary>>,
          List<OrderSummary>,
          Stream<List<OrderSummary>>
        >
    with
        $FutureModifier<List<OrderSummary>>,
        $StreamProvider<List<OrderSummary>> {
  /// The signed-in buyer's orders, newest first.
  BuyerOrdersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'buyerOrdersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$buyerOrdersHash();

  @$internal
  @override
  $StreamProviderElement<List<OrderSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<OrderSummary>> create(Ref ref) {
    return buyerOrders(ref);
  }
}

String _$buyerOrdersHash() => r'0991731ab4dc16d8582c7c63d457b4a440733f45';

/// The signed-in seller's settlements, newest first (P2-03).

@ProviderFor(sellerSettlements)
final sellerSettlementsProvider = SellerSettlementsProvider._();

/// The signed-in seller's settlements, newest first (P2-03).

final class SellerSettlementsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Settlement>>,
          List<Settlement>,
          Stream<List<Settlement>>
        >
    with $FutureModifier<List<Settlement>>, $StreamProvider<List<Settlement>> {
  /// The signed-in seller's settlements, newest first (P2-03).
  SellerSettlementsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sellerSettlementsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sellerSettlementsHash();

  @$internal
  @override
  $StreamProviderElement<List<Settlement>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Settlement>> create(Ref ref) {
    return sellerSettlements(ref);
  }
}

String _$sellerSettlementsHash() => r'd9bb3dd20caecbd61733e1ff69e4490def8a5410';

/// How many of the signed-in buyer's orders changed since they last opened
/// them (P2-05): the badge on the Orders tab.

@ProviderFor(unseenBuyerOrders)
final unseenBuyerOrdersProvider = UnseenBuyerOrdersProvider._();

/// How many of the signed-in buyer's orders changed since they last opened
/// them (P2-05): the badge on the Orders tab.

final class UnseenBuyerOrdersProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// How many of the signed-in buyer's orders changed since they last opened
  /// them (P2-05): the badge on the Orders tab.
  UnseenBuyerOrdersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unseenBuyerOrdersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unseenBuyerOrdersHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unseenBuyerOrders(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unseenBuyerOrdersHash() => r'e06a3d2768e14c3adff3a122654831d8e34553b1';

/// The same for the signed-in seller's orders.

@ProviderFor(unseenSellerOrders)
final unseenSellerOrdersProvider = UnseenSellerOrdersProvider._();

/// The same for the signed-in seller's orders.

final class UnseenSellerOrdersProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// The same for the signed-in seller's orders.
  UnseenSellerOrdersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unseenSellerOrdersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unseenSellerOrdersHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unseenSellerOrders(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unseenSellerOrdersHash() =>
    r'0318491e995dffcfe1fc03bdaa3796fdfacaec38';

/// Messages about one request, for the signed-in buyer or seller (P2-06).

@ProviderFor(requestMessages)
final requestMessagesProvider = RequestMessagesFamily._();

/// Messages about one request, for the signed-in buyer or seller (P2-06).

final class RequestMessagesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RequestMessage>>,
          List<RequestMessage>,
          Stream<List<RequestMessage>>
        >
    with
        $FutureModifier<List<RequestMessage>>,
        $StreamProvider<List<RequestMessage>> {
  /// Messages about one request, for the signed-in buyer or seller (P2-06).
  RequestMessagesProvider._({
    required RequestMessagesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'requestMessagesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$requestMessagesHash();

  @override
  String toString() {
    return r'requestMessagesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<RequestMessage>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RequestMessage>> create(Ref ref) {
    final argument = this.argument as String;
    return requestMessages(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RequestMessagesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$requestMessagesHash() => r'11521dc98a90539ce050e5aa2bfc0a2f8f59d562';

/// Messages about one request, for the signed-in buyer or seller (P2-06).

final class RequestMessagesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<RequestMessage>>, String> {
  RequestMessagesFamily._()
    : super(
        retry: null,
        name: r'requestMessagesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Messages about one request, for the signed-in buyer or seller (P2-06).

  RequestMessagesProvider call(String requestId) =>
      RequestMessagesProvider._(argument: requestId, from: this);

  @override
  String toString() => r'requestMessagesProvider';
}
