// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sellerReviews)
final sellerReviewsProvider = SellerReviewsFamily._();

final class SellerReviewsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Review>>,
          List<Review>,
          Stream<List<Review>>
        >
    with $FutureModifier<List<Review>>, $StreamProvider<List<Review>> {
  SellerReviewsProvider._({
    required SellerReviewsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'sellerReviewsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sellerReviewsHash();

  @override
  String toString() {
    return r'sellerReviewsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Review>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Review>> create(Ref ref) {
    final argument = this.argument as String;
    return sellerReviews(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SellerReviewsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sellerReviewsHash() => r'341d15f2fc7f8aa9892bc97de14183bfe783af31';

final class SellerReviewsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Review>>, String> {
  SellerReviewsFamily._()
    : super(
        retry: null,
        name: r'sellerReviewsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SellerReviewsProvider call(String sellerId) =>
      SellerReviewsProvider._(argument: sellerId, from: this);

  @override
  String toString() => r'sellerReviewsProvider';
}

@ProviderFor(shopRatingOf)
final shopRatingOfProvider = ShopRatingOfFamily._();

final class ShopRatingOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<ShopRating>,
          ShopRating,
          Stream<ShopRating>
        >
    with $FutureModifier<ShopRating>, $StreamProvider<ShopRating> {
  ShopRatingOfProvider._({
    required ShopRatingOfFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'shopRatingOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$shopRatingOfHash();

  @override
  String toString() {
    return r'shopRatingOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<ShopRating> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<ShopRating> create(Ref ref) {
    final argument = this.argument as String;
    return shopRatingOf(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ShopRatingOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$shopRatingOfHash() => r'e706946713b588272bc33742e502a2b45ca7ef88';

final class ShopRatingOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<ShopRating>, String> {
  ShopRatingOfFamily._()
    : super(
        retry: null,
        name: r'shopRatingOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ShopRatingOfProvider call(String sellerId) =>
      ShopRatingOfProvider._(argument: sellerId, from: this);

  @override
  String toString() => r'shopRatingOfProvider';
}

@ProviderFor(orderReview)
final orderReviewProvider = OrderReviewFamily._();

final class OrderReviewProvider
    extends $FunctionalProvider<AsyncValue<Review?>, Review?, Stream<Review?>>
    with $FutureModifier<Review?>, $StreamProvider<Review?> {
  OrderReviewProvider._({
    required OrderReviewFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'orderReviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$orderReviewHash();

  @override
  String toString() {
    return r'orderReviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Review?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Review?> create(Ref ref) {
    final argument = this.argument as String;
    return orderReview(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is OrderReviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$orderReviewHash() => r'f8183b6f0d786bc22963521aea7eb9f53bdfa4d5';

final class OrderReviewFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Review?>, String> {
  OrderReviewFamily._()
    : super(
        retry: null,
        name: r'orderReviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  OrderReviewProvider call(String orderId) =>
      OrderReviewProvider._(argument: orderId, from: this);

  @override
  String toString() => r'orderReviewProvider';
}
