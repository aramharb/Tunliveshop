import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/admin/data/admin_repository.dart';
import 'package:souk_live/features/admin/data/fake_admin_repository.dart';
import 'package:souk_live/features/auctions/data/auction_repository.dart';
import 'package:souk_live/features/auctions/data/fake_auction_repository.dart';
import 'package:souk_live/features/chat/data/chat_repository.dart';
import 'package:souk_live/features/chat/data/fake_chat_repository.dart';
import 'package:souk_live/features/auth/data/auth_repository.dart';
import 'package:souk_live/features/auth/data/fake_auth_repository.dart';
import 'package:souk_live/features/auth/domain/app_user.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/discovery/data/fake_product_feed_repository.dart';
import 'package:souk_live/features/discovery/data/browsing_repository.dart';
import 'package:souk_live/features/discovery/data/fake_browsing_repository.dart';
import 'package:souk_live/features/discovery/data/live_repository.dart';
import 'package:souk_live/features/discovery/data/product_feed_repository.dart';
import 'package:souk_live/features/finance/data/fake_finance_repository.dart';
import 'package:souk_live/features/finance/data/finance_repository.dart';
import 'package:souk_live/features/notifications/data/fake_notification_repository.dart';
import 'package:souk_live/features/reviews/data/fake_review_repository.dart';
import 'package:souk_live/features/reviews/data/review_repository.dart';
import 'package:souk_live/features/score/data/fake_score_repository.dart';
import 'package:souk_live/features/score/data/score_repository.dart';
import 'package:souk_live/features/social/data/fake_social_repository.dart';
import 'package:souk_live/features/social/data/social_repository.dart';
import 'package:souk_live/features/notifications/data/notification_repository.dart';
import 'package:souk_live/features/seller_application/data/fake_seller_application_repository.dart';
import 'package:souk_live/features/seller_application/data/seller_application_repository.dart';
import 'package:souk_live/features/live/data/fake_live_sync.dart';
import 'package:souk_live/features/live/data/live_sync_engine.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/data/order_repository.dart';
import 'package:souk_live/features/profile/data/fake_profile_repository.dart';
import 'package:souk_live/features/profile/data/profile_repository.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/purchases/data/purchase_repository.dart';
import 'package:souk_live/features/seller_items/data/fake_item_repository.dart';
import 'package:souk_live/features/coupons/data/coupon_repository.dart';
import 'package:souk_live/features/coupons/data/fake_coupon_repository.dart';
import 'package:souk_live/features/audience/data/audience_repository.dart';
import 'package:souk_live/features/audience/data/fake_audience_repository.dart';
import 'package:souk_live/features/loyalty/data/fake_loyalty_repository.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';
import 'package:souk_live/features/trust/data/trust_repository.dart';
import 'package:souk_live/features/loyalty/data/loyalty_repository.dart';
import 'package:souk_live/features/offers/data/fake_offer_repository.dart';
import 'package:souk_live/features/offers/data/offer_repository.dart';
import 'package:souk_live/features/flash_sales/data/fake_flash_sale_repository.dart';
import 'package:souk_live/features/flash_sales/data/flash_sale_repository.dart';
import 'package:souk_live/features/messages/data/fake_message_repository.dart';
import 'package:souk_live/features/messages/data/message_repository.dart';
import 'package:souk_live/features/shop/data/fake_shop_repository.dart';
import 'package:souk_live/features/shop/data/shop_repository.dart';
import 'package:souk_live/features/seller_items/data/item_repository.dart';

part 'repositories.g.dart';

/// Composition root for data sources. In mock mode every repository is a fake
/// over one shared [FakeBackend]. The Supabase versions arrive in Milestone 4,
/// when the keys exist; until then the other modes stop with a clear message.
Never _realBackendMissing() => throw UnimplementedError(
  'Real backend is not wired yet (Milestone 4). Run with APP_MODE=mock.',
);

@Riverpod(keepAlive: true)
FakeBackend fakeBackend(Ref ref) {
  final backend = FakeBackend(adminDemo: true);
  ref.onDispose(backend.dispose);
  return backend;
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => ref.watch(appEnvProvider).usesFakeData
    ? FakeAuthRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

@Riverpod(keepAlive: true)
ItemRepository itemRepository(Ref ref) => ref.watch(appEnvProvider).usesFakeData
    ? FakeItemRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

@Riverpod(keepAlive: true)
LiveRepository liveRepository(Ref ref) => ref.watch(appEnvProvider).usesFakeData
    ? FakeLiveRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// Each buyer's own searches and views, and "Lik inti" (P4-21).
@Riverpod(keepAlive: true)
BrowsingRepository browsingRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeBrowsingRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// Products on sale for the buyer's Accueil (P4-14).
@Riverpod(keepAlive: true)
ProductFeedRepository productFeedRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeProductFeedRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

@Riverpod(keepAlive: true)
PurchaseRepository purchaseRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakePurchaseRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeProfileRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

@Riverpod(keepAlive: true)
ShopRepository shopRepository(Ref ref) => ref.watch(appEnvProvider).usesFakeData
    ? FakeShopRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

@Riverpod(keepAlive: true)
AuctionRepository auctionRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeAuctionRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

@Riverpod(keepAlive: true)
ChatRepository chatRepository(Ref ref) => ref.watch(appEnvProvider).usesFakeData
    ? FakeChatRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

@Riverpod(keepAlive: true)
OrderRepository orderRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeOrderRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// Reviews of sellers (P3-05).
@Riverpod(keepAlive: true)
ReviewRepository reviewRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeReviewRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// Public points and money figures, and reports of sellers (scope 18.7).
@Riverpod(keepAlive: true)
ScoreRepository scoreRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeScoreRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// The admin screen, mock and dev builds only (scope 18.7).
@Riverpod(keepAlive: true)
AdminRepository adminRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeAdminRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// Private messages, blocks and reports (P3-04).
@Riverpod(keepAlive: true)
MessageRepository messageRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeMessageRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// Seller discount codes (P3-07).
@Riverpod(keepAlive: true)
CouponRepository couponRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeCouponRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// Loyalty points and seller programs (P3-09).
@Riverpod(keepAlive: true)
LoyaltyRepository loyaltyRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeLoyaltyRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// The person's own standing and appeals (P3-12).
@Riverpod(keepAlive: true)
TrustRepository trustRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeTrustRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// Audience tools in a live (P3-10).
@Riverpod(keepAlive: true)
AudienceRepository audienceRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeAudienceRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// Buyer price offers in a live (P3-07).
@Riverpod(keepAlive: true)
OfferRepository offerRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeOfferRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// Flash sales in a live (P3-06).
@Riverpod(keepAlive: true)
FlashSaleRepository flashSaleRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeFlashSaleRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// Follows, bookmarks and saved searches (P3-01).
@Riverpod(keepAlive: true)
SocialRepository socialRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeSocialRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// Notifications and their preferences (P2-10).
@Riverpod(keepAlive: true)
NotificationRepository notificationRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeNotificationRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// Applying to sell (P2-08).
@Riverpod(keepAlive: true)
SellerApplicationRepository sellerApplicationRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeSellerApplicationRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// The seller's expenses (P2-07).
@Riverpod(keepAlive: true)
FinanceRepository financeRepository(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeFinanceRepository(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// Live snapshots for the resync after a dropped connection (P1-09).
@Riverpod(keepAlive: true)
LiveSnapshotSource liveSnapshotSource(Ref ref) =>
    ref.watch(appEnvProvider).usesFakeData
    ? FakeLiveSnapshotSource(ref.watch(fakeBackendProvider))
    : _realBackendMissing();

/// The clock the screens count down with: the fake backend's in mock mode,
/// so tests can move time. The real app uses the phone clock; deadlines are
/// always decided by the server (scope 4.3).
@Riverpod(keepAlive: true)
DateTime Function() appClock(Ref ref) => ref.watch(appEnvProvider).usesFakeData
    ? ref.watch(fakeBackendProvider).clock
    : DateTime.now;

/// The signed-in user, or null.
@Riverpod(keepAlive: true)
Stream<AppUser?> currentUser(Ref ref) =>
    ref.watch(authRepositoryProvider).watchUser();

/// Display names for sellers and buyers shown in lists (mock mode reads the
/// fake backend; the real version reads `profiles`).
@riverpod
String userName(Ref ref, String userId) {
  if (!ref.watch(appEnvProvider).usesFakeData) return '';
  return ref.watch(fakeBackendProvider).users[userId]?.displayName ?? '';
}
