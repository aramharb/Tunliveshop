import 'dart:async';

import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/auth/domain/app_user.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';
import 'package:souk_live/features/finance/domain/finance.dart';
import 'package:souk_live/features/seller_application/domain/seller_application.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/domain/order_request.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/shop/domain/shop.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// In-memory stand-in for Supabase in mock mode. All fake repositories share
/// one instance, so a buyer's Buy Now shows up on the seller's screen.
///
/// Every change calls [notify]; [watch] turns a read into a live stream.
class FakeBackend {
  FakeBackend({
    DateTime Function()? clock,
    this.latency = const Duration(milliseconds: 150),
    bool seed = true,
  }) : clock = clock ?? DateTime.now {
    if (seed) _seed(FakeSeed(this.clock()));
  }

  final DateTime Function() clock;

  /// Simulated network delay on writes and searches. Zero in tests.
  final Duration latency;

  final Map<String, AppUser> users = {};
  final Map<String, SellerItem> items = {};
  final Map<String, LiveSession> lives = {};

  /// Creation order of lives, used for the "newest" sort.
  final Map<String, int> liveOrder = {};

  /// liveId -> pinned itemId.
  final Map<String, String> pinned = {};
  final Map<String, Purchase> purchases = {};
  final Map<String, Auction> auctions = {};
  final Map<String, Bid> bids = {};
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
