import 'dart:async';

import 'package:souk_live/features/discovery/domain/browsing.dart';
import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/features/messages/domain/direct_message.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/audience/domain/audience.dart';
import 'package:souk_live/features/coupons/domain/coupon.dart';
import 'package:souk_live/features/loyalty/domain/loyalty.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/flash_sales/domain/flash_sale.dart';
import 'package:souk_live/features/auth/domain/app_user.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';
import 'package:souk_live/features/finance/domain/finance.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/seller_application/domain/seller_application.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/domain/order_request.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/shop/domain/shop.dart';
import 'package:souk_live/features/seller_items/domain/inventory.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/social/domain/social.dart';
import 'package:souk_live/features/reviews/domain/review.dart';
import 'package:souk_live/features/trust/domain/account_freeze.dart';
import 'package:souk_live/features/trust/domain/trust.dart';
import 'package:souk_live/core/fake/fake_admin_demo.dart';
import 'package:souk_live/features/score/domain/score.dart';

/// In-memory stand-in for Supabase in mock mode. All fake repositories share
/// one instance, so a buyer's Buy Now shows up on the seller's screen.
///
/// Every change calls [notify]; [watch] turns a read into a live stream.
class FakeBackend {
  FakeBackend({
    DateTime Function()? clock,
    this.latency = const Duration(milliseconds: 150),
    bool seed = true,

    /// Adds the admin account and examples to manage (scope 18.7). Off in
    /// the tests that count users or orders.
    bool adminDemo = false,
  }) : clock = clock ?? DateTime.now {
    if (seed) _seed(FakeSeed(this.clock()));
    if (seed && adminDemo) seedAdminDemo(this);
  }

  final DateTime Function() clock;

  /// Simulated network delay on writes and searches. Zero in tests.
  final Duration latency;

  final Map<String, AppUser> users = {};
  final Map<String, SellerItem> items = {};

  /// When each product was added (`items.created_at`), for the feed (P4-14).
  final Map<String, DateTime> itemCreatedAt = {};
  final Map<String, LiveSession> lives = {};

  /// Creation order of lives, used for the "newest" sort.
  final Map<String, int> liveOrder = {};

  /// liveId -> pinned itemId.
  final Map<String, String> pinned = {};
  final Map<String, Purchase> purchases = {};
  final Map<String, Auction> auctions = {};

  /// Discount codes by id (P3-07).
  final Map<String, Coupon> coupons = {};

  /// Flash sales by id (P3-06).
  final Map<String, FlashSale> flashSales = {};

  /// Buyer price offers by id (P3-07).
  final Map<String, PriceOffer> offers = {};

  /// Loyalty points history and seller programs by seller (P3-09).
  final List<LoyaltyEntry> loyaltyPoints = [];
  final Map<String, LoyaltyProgram> loyaltyPrograms = {};

  /// Audience tools (P3-10): liveId -> userId -> (joined, last seen);
  /// (live, user) -> mute end; sellerId -> blocked words; polls by id and
  /// votes by (poll, user).
  final Map<String, Map<String, (DateTime, DateTime)>> liveViewers = {};
  final Map<(String, String), DateTime> mutes = {};
  final Map<String, Set<String>> blockedWords = {};
  final Map<String, LivePoll> polls = {};
  final Map<(String, String), int> pollVotes = {};

  /// Live statistics (P3-11): when (follower, seller) followed, and who
  /// shared each live.
  final Map<(String, String), DateTime> followedAt = {};
  final Map<String, Set<String>> liveShares = {};

  /// Trust (P3-12): the owner's numbers, overrides and appeals.
  TrustSettings trustSettings = const TrustSettings();
  final Map<String, AccountRestriction> restrictions = {};
  final List<RestrictionAppeal> appeals = [];

  /// Account safety: hacked-account reports by user, and when each person
  /// last signed out their other phones.
  final Map<String, AccountFreeze> accountFreezes = {};
  final Map<String, DateTime> otherDevicesSignedOutAt = {};
  final Map<String, Bid> bids = {};

  /// Automatic bids by (auction, bidder) (P4-01).
  final Map<(String, String), AutoBid> autoBids = {};
  int autoBidSeq = 0;

  /// (live, item) pairs where the seller opened pre-bidding (P4-02).
  final Set<(String, String)> preBidding = {};

  /// Pre-bids by (live, item, bidder) (P4-02).
  final Map<(String, String, String), PreBid> preBids = {};
  final Map<String, DeliveryAddress> addresses = {};

  /// Orders by id, one per (live, buyer) with a reservation.
  final Map<String, Order> orders = {};

  /// Order history, oldest first.
  final List<OrderEvent> orderEvents = [];

  /// orderId -> the seller's private note.
  final Map<String, String> orderNotes = {};

  /// (orderId, userId) -> when that person last opened the order.
  final Map<(String, String), DateTime> orderReads = {};

  /// Buyer requests on orders, by id (P2-06).
  final Map<String, OrderRequest> orderRequests = {};
  final List<RequestMessage> requestMessages = [];

  /// Scores (scope 18.7): the admin's point lines, the buyers' reports of
  /// sellers by id, and the closed seller profiles with their reason.
  final List<ScoreEntry> scoreAdjustments = [];
  final Map<String, SellerReport> sellerReports = {};
  final Map<String, String> closedSellers = {};

  /// Reviews by id (P3-05) and reports sent to the owner.
  final Map<String, Review> reviews = {};
  final List<
    ({String reporterId, String targetType, String targetId, String reason})
  >
  reports = [];

  /// Private messages (P3-04): conversations by id, messages oldest first,
  /// and blocks as (blocker, blocked).
  final Map<String, Conversation> conversations = {};
  final List<DirectMessage> directMessages = [];
  final Set<(String, String)> blocks = {};

  /// Follows (follower -> sellers), bookmarks and saved searches (P3-01).
  final Map<String, Set<String>> follows = {};
  final List<Bookmark> bookmarks = [];
  final Map<String, SavedSearch> savedSearches = {};

  /// Buyers' searches and opened products, lives and shops, newest last
  /// (`browsing_events`).
  final List<BrowseEvent> browsing = [];

  /// Notifications, oldest first, and preferences by user (P2-10).
  final List<AppNotification> notifications = [];

  /// Lives whose one-hour reminder went out (`lives.reminder_sent_at`).
  final Set<String> liveRemindersSent = {};
  final Map<String, NotificationPrefs> notificationPrefs = {};

  /// Writes a notification like the server's `notify_user`: nothing when
  /// the person turned that group off.
  void notifyUser(
    String? userId,
    NotificationKind kind, [
    Map<String, Object?> data = const {},
  ]) {
    if (userId == null) return;
    if (!(notificationPrefs[userId] ?? const NotificationPrefs()).allows(
      kind,
    )) {
      return;
    }
    notifications.add(
      AppNotification(
        id: 'n-${notifications.length + 1}',
        userId: userId,
        kind: kind,
        createdAt: clock(),
        data: data,
      ),
    );
  }

  /// Takes one piece out of stock and warns the seller when it runs low,
  /// like the server's `notify_low_stock`.
  void takeOneFromStock(SellerItem item) {
    final left = item.stock - 1;
    items[item.id] = item.copyWith(stock: left);
    if (item.stock > lowStockThreshold && left <= lowStockThreshold) {
      notifyUser(item.sellerId, NotificationKind.lowStock, {
        'item_id': item.id,
        'title': item.title,
        'stock': left,
      });
    }
  }

  /// Puts one piece back in stock (cancelled, expired or returned order). It
  /// never fails: a buyer's item that no longer has a place among those on
  /// sale comes back inactive (`items_buyer_rules`, ADR 0022).
  void putOneBackInStock(String itemId) {
    final item = items[itemId];
    if (item == null) return;
    final back = item.copyWith(stock: item.stock + 1);
    final refused =
        item.status == ItemStatus.active &&
        !(users[item.sellerId]?.isSeller ?? false) &&
        buyerItemRefusal(back, before: item, all: items.values) != null;
    items[itemId] = refused ? back.copyWith(status: ItemStatus.inactive) : back;
  }

  /// Adds to the order history and tells the other party, like the
  /// server's `notify_order_event`.
  void addOrderEvent(OrderEvent event) {
    orderEvents.add(event);
    final order = orders[event.orderId];
    if (order == null || event.status == OrderStatus.open) return;
    final toSeller = event.actorId == order.buyerId;
    notifyUser(
      toSeller ? order.sellerId : order.buyerId,
      NotificationKind.orderUpdate,
      {
        'order_id': order.id,
        'number': order.number,
        'status': event.status.name,
        'to_seller': toSeller,
      },
    );
  }

  /// Applications to sell, by id (P2-08).
  final Map<String, SellerApplication> sellerApplications = {};

  /// Sellers' expenses, by id (P2-07).
  final Map<String, Expense> expenses = {};

  /// Cash handed over by delivery companies, by id.
  final Map<String, Settlement> settlements = {};

  /// Comments and seller messages by id (sale events are derived).
  final Map<String, ChatMessage> chat = {};

  /// liveId -> pinned chat message id.
  final Map<String, String> pinnedMessages = {};

  /// liveId -> reaction total.
  final Map<String, int> reactions = {};

  /// liveId -> the latest reactions, newest last.
  final Map<String, List<ReactionEvent>> recentReactions = {};

  /// sellerId -> shop.
  final Map<String, Shop> shops = {};

  /// The signed-in user in mock mode.
  String? currentUserId;

  final StreamController<void> _changes = StreamController<void>.broadcast();

  void _seed(FakeSeed seed) {
    for (final u in seed.users) {
      users[u.id] = u;
    }
    for (final i in seed.items) {
      items[i.id] = i;
      itemCreatedAt[i.id] = seed.itemAddedAt(i);
    }
    for (final l in seed.lives) {
      addLive(l, notifyListeners: false);
    }
    pinned.addAll(seed.pinned);
    for (final a in seed.addresses) {
      addresses[a.id] = a;
    }
    for (final s in seed.shops) {
      shops[s.sellerId] = s;
    }
  }

  void addLive(LiveSession live, {bool notifyListeners = true}) {
    lives[live.id] = live;
    liveOrder.putIfAbsent(live.id, () => liveOrder.length);
    if (notifyListeners) notify();
  }

  /// Waits [latency], like a network round trip.
  Future<void> delay() =>
      latency == Duration.zero ? Future<void>.value() : Future.delayed(latency);

  void notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  /// Emits [read] now and again after every change.
  Stream<T> watch<T>(T Function() read) {
    StreamSubscription<void>? sub;
    late final StreamController<T> controller;
    controller = StreamController<T>(
      onListen: () {
        controller.add(read());
        sub = _changes.stream.listen((_) => controller.add(read()));
      },
      // Not returning the cancel future: `.first` waits for it, and in
      // widget tests it completes in a zone the test clock never runs.
      onCancel: () => unawaited(sub?.cancel()),
    );
    return controller.stream;
  }

  Future<void> dispose() => _changes.close();
}
