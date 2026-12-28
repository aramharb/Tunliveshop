import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/env/app_env.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/share/share_service.dart';
import 'package:souk_live/features/analytics/presentation/live_stats_sheet.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/social/data/fake_social_repository.dart';
import 'package:souk_live/l10n/aeb_fallback_localizations.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

import '../support/pump_app.dart';
import '../support/recording_share.dart';

/// P2-09: the seller opens a finished live's summary, exports it, then reads
/// their statistics.
void main() {
  testWidgets('post-live summary and statistics', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final now = db.clock();
    db.lives['l9'] = db.lives['l1']!.copyWith(
      id: 'l9',
      sellerId: 's1',
      title: 'Fripe s1',
      productIds: const ['s1-1', 's1-2'],
    );
    await FakePurchaseRepository(db)
        .buyNow(purchaseId: 'p1', liveId: 'l9', itemId: 's1-1', buyerId: 'b1');
    final repo = FakeOrderRepository(db);
    final id = (await repo.watchBuyerOrders('b1').first).single.order.id;
    await repo.checkout(orderId: id, buyerId: 'b1', addressId: 'a-b1-1');
    await repo.confirmOrder(orderId: id, sellerId: 's1');
    db.addLive(
      db.lives['l9']!.copyWith(
        status: LiveStatus.ended,
        startedAt: now.subtract(const Duration(hours: 1)),
        endedAt: now,
        peakViewerCount: 20,
      ),
    );
    final price = db.purchases['p1']!.priceMillimes;

    final share = RecordingShare();
    await pumpApp(
      tester,
      db,
      signInAsSeller: true,
      overrides: [shareServiceProvider.overrideWithValue(share)],
    );
    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('studioLive-l9')));
    await tester.tap(find.byKey(const Key('studioLive-l9')));
    await tester.pumpAndSettle();

    String fact(String name) => tester
        .widget<Text>(
          find
              .descendant(
                of: find.byKey(Key('summary-$name')),
                matching: find.byType(Text),
              )
              .last,
        )
        .data!;
    expect(fact('value'), formatMillimes(price));
    expect(fact('duration'), '01:00:00');
    expect(fact('peak'), '20');
    expect(fact('conversion'), '5%');
    await scrollTo(tester, find.byKey(const Key('summarySold-s1-1')));
    expect(find.byKey(const Key('summarySold-s1-1')), findsOneWidget);
    await scrollTo(tester, find.byKey(const Key('summaryUnsold-s1-2')));
    expect(find.byKey(const Key('summaryUnsold-s1-2')), findsOneWidget);

    await tester.tap(find.byKey(const Key('summaryExport')));
    await tester.pumpAndSettle();
    expect(share.files.values.single, contains('buy_now'));

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hub'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('analytics')));
    await tester.pumpAndSettle();
    String stat(String name) => tester
        .widget<Text>(
          find
              .descendant(
                of: find.byKey(Key('stat-$name')),
                matching: find.byType(Text),
              )
              .last,
        )
        .data!;
    expect(stat('orders'), '1');
    expect(stat('products'), '1');
    expect(stat('confirmation'), '100%');
    expect(find.byKey(const Key('stat-previous')), findsOneWidget);
    // P3-11: conversion, top products and the CSV export.
    await scrollTo(tester, find.byKey(const Key('stat-conversion')));
    expect(stat('conversion'), endsWith('%'));
    await scrollTo(tester, find.byKey(const Key('stat-product-s1-1')));
    expect(find.byKey(const Key('stat-product-s1-1')), findsOneWidget);
    share.files.clear();
    await tester.tap(find.byKey(const Key('analyticsExport')));
    await tester.pumpAndSettle();
    final csv = share.files.entries.single;
    expect(csv.key, startsWith('fripilive-analytics-'));
    expect(csv.value, startsWith('metric,value,previous_period'));
    expect(csv.value, contains('conversion_rate'));
  });

  testWidgets('on-air numbers count a share and a new follower', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final share = RecordingShare();
    await pumpApp(
      tester,
      db,
      signInAsSeller: false,
      overrides: [shareServiceProvider.overrideWithValue(share)],
    );
    await openLives(tester);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shareLive')).first);
    await tester.pumpAndSettle();
    expect(share.texts, isNotEmpty);
    expect(db.liveShares['l1'], isNotEmpty);

    // The seller of l1 reads the on-air numbers.
    db.addLive(
      db.lives['l1']!.copyWith(
        startedAt: db.clock().subtract(const Duration(minutes: 5)),
      ),
    );
    await FakeSocialRepository(
      db,
    ).setFollow(userId: 'b3', sellerId: db.lives['l1']!.sellerId, follow: true);
    db.currentUserId = db.lives['l1']!.sellerId;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv(mode: AppMode.mock)),
          fakeBackendProvider.overrideWithValue(db),
        ],
        child: const MaterialApp(
          locale: Locale('aeb'),
          localizationsDelegates: aebLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: LiveStatsView(liveId: 'l1')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    String stat(String name) => tester
        .widget<Text>(
          find
              .descendant(
                of: find.byKey(Key('liveStat-$name')),
                matching: find.byType(Text),
              )
              .last,
        )
        .data!;
    expect(find.byKey(const Key('liveStat-viewers')), findsOneWidget);
    expect(find.byKey(const Key('liveStat-duration')), findsOneWidget);
    for (final name in ['followers', 'shares']) {
      await tester.scrollUntilVisible(
        find.byKey(Key('liveStat-$name')),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(stat(name), '1');
    }
  });
}
