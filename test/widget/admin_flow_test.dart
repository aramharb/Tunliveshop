import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app.dart';
import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/env/app_env.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/auth/data/fake_auth_repository.dart';
import 'package:souk_live/features/score/domain/score.dart';

import '../support/pump_app.dart';

/// Scope 18.7 on screen: public figures, reports of sellers, admin.
void main() {
  late FakeBackend db;

  setUp(() => db = FakeBackend(latency: Duration.zero, adminDemo: true));
  tearDown(() => db.dispose());

  Future<void> tap(WidgetTester tester, String key) async {
    final finder = find.byKey(Key(key));
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String path) async {
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
        .read(appRouterProvider)
        .go(path);
    await tester.pumpAndSettle();
  }

  void figures(WidgetTester tester, Map<String, String> expected) {
    for (final MapEntry(:key, value: text) in expected.entries) {
      expect(
        find.descendant(of: find.byKey(Key(key)), matching: find.text(text)),
        findsOneWidget,
        reason: key,
      );
    }
  }

  Future<void> signIn(WidgetTester tester, String button) async {
    await pumpApp(tester, db);
    await tap(tester, button);
  }

  testWidgets('the four figures: own profile, shop, mini boutique', (
    tester,
  ) async {
    await signIn(tester, 'devLoginBuyer');
    await open(tester, AppRoutes.profile);
    figures(tester, {
      'buyerScore': 'Score chari: 0',
      'sellerPoints': 'Points bayya3: -',
      'moneyBought': 'Chra b 0 DT',
      'moneySold': 'Be3 b 0 DT',
    });
    expect(find.byKey(const Key('admin')), findsNothing);

    await open(tester, AppRoutes.shopFor('s2'));
    figures(tester, {
      'sellerPoints': 'Points bayya3: 9.0',
      'moneySold': 'Be3 b 164 DT',
    });
    expect(find.byKey(const Key('sellerClosed')), findsNothing);

    await open(tester, AppRoutes.shopFor('b2'));
    figures(tester, {
      'buyerScore': 'Score chari: 20',
      'moneyBought': 'Chra b 111 DT',
    });
    // Only sellers are reported.
    expect(find.byKey(const Key('reportSeller')), findsNothing);
  });

  testWidgets('a buyer reports a seller once, with a reason', (tester) async {
    await signIn(tester, 'devLoginBuyer');
    await open(tester, AppRoutes.shopFor('s2'));
    await tap(tester, 'reportSeller');
    FilledButton send() =>
        tester.widget(find.byKey(const Key('reportSellerSend')));
    expect(send().onPressed, isNull);
    await tap(tester, 'reportReason-neverDelivered');
    await tester.enterText(
      find.byKey(const Key('reportSellerNote')),
      'Jem3a w ena nestanna',
    );
    await tap(tester, 'reportSellerSend');
    final report = db.sellerReports.values.singleWhere(
      (r) => r.sellerId == 's2',
    );
    expect(report.reason, ReportReason.neverDelivered);
    expect(report.note, 'Jem3a w ena nestanna');

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tap(tester, 'reportSeller');
    expect(find.byKey(const Key('reportSellerSend')), findsNothing);
    expect(find.textContaining('Deja signalit'), findsOneWidget);
  });

  testWidgets('a closed seller: the page says it, nothing to buy', (
    tester,
  ) async {
    db.closedSellers['s2'] = 'test';
    await signIn(tester, 'devLoginBuyer');
    await open(tester, AppRoutes.shopFor('s2'));
    figures(tester, {'sellerClosed': 'Boutique msakkra'});
    expect(find.byKey(const Key('product-s2-2')), findsNothing);
    expect(find.byKey(const Key('shopLive-l1')), findsNothing);

    await open(tester, AppRoutes.productFor('s2-2'));
    expect(find.byKey(const Key('productSellerClosed')), findsOneWidget);
    expect(find.byKey(const Key('productBuy')), findsNothing);
    expect(find.byKey(const Key('productPropose')), findsNothing);
  });

  testWidgets('admin: finds a seller, gives points, closes, reopens', (
    tester,
  ) async {
    await signIn(tester, 'devLoginAdmin');
    await open(tester, AppRoutes.profile);
    await tap(tester, 'admin');
    await tap(tester, 'adminFilter-closed');
    expect(find.byKey(const Key('adminUser-s7')), findsOneWidget);
    expect(find.byKey(const Key('adminUser-s4')), findsNothing);
    await tap(tester, 'adminFilter-sellers');
    await tester.enterText(find.byKey(const Key('adminSearch')), 'hamma');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('adminUser-s2')), findsNothing);
    await tap(tester, 'adminUser-s4');

    // A buyer reported this seller: looked at.
    await tap(tester, 'adminCloseReport-demo-report');
    expect(db.sellerReports['demo-report']!.status, ReportStatus.closed);

    // Points need a number and a reason.
    await tap(tester, 'adminAssignPoints');
    await tap(tester, 'adminMinus');
    await tester.enterText(find.byKey(const Key('adminPoints')), '3');
    await tester.pump();
    FilledButton save() =>
        tester.widget(find.byKey(const Key('adminPointsSave')));
    expect(save().onPressed, isNull);
    await tester.enterText(
      find.byKey(const Key('adminReason')),
      'Produit ghalet',
    );
    await tester.pump();
    await tap(tester, 'adminPointsSave');
    expect(db.scoreAdjustments.last.points, -3);
    expect(find.textContaining('Produit ghalet'), findsWidgets);

    // Closing needs a reason and a confirmation.
    await tap(tester, 'adminClose');
    FilledButton confirm() =>
        tester.widget(find.byKey(const Key('adminCloseConfirm')));
    expect(confirm().onPressed, isNull);
    await tester.enterText(find.byKey(const Key('adminReason')), 'Signalet');
    await tester.pump();
    await tap(tester, 'adminCloseConfirm');
    expect(db.closedSellers['s4'], 'Signalet');
    expect(find.byKey(const Key('sellerClosed')), findsOneWidget);

    await tap(tester, 'adminReopen');
    await tap(tester, 'adminReopenConfirm');
    expect(db.closedSellers, isNot(contains('s4')));
    expect(find.byKey(const Key('sellerClosed')), findsNothing);
  });

  testWidgets('admin: a buyer has statistics but no closing', (tester) async {
    await signIn(tester, 'devLoginAdmin');
    await open(tester, AppRoutes.adminUserFor('b4'));
    figures(tester, {'buyerScore': 'Score chari: -15'});
    expect(find.byKey(const Key('adminBought')), findsOneWidget);
    expect(find.text('-10'), findsOneWidget);
    expect(find.byKey(const Key('adminClose')), findsNothing);
  });

  testWidgets('admin pages fit in every language', (tester) async {
    await pumpApp(tester, db);
    for (final code in ['ar', 'fr', 'en', 'aeb']) {
      await tap(tester, 'language-$code');
      await tap(tester, 'devLoginAdmin');
      await open(tester, AppRoutes.admin);
      expect(find.byKey(const Key('adminUser-b1')), findsOneWidget);
      await open(tester, AppRoutes.adminUserFor('s4'));
      expect(find.byKey(const Key('adminClose')), findsOneWidget);
      expect(tester.takeException(), isNull, reason: code);
      db
        ..currentUserId = null
        ..notify();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a buyer never reaches the admin page', (tester) async {
    await signIn(tester, 'devLoginBuyer');
    for (final path in [AppRoutes.admin, AppRoutes.adminUserFor('s2')]) {
      await open(tester, path);
      expect(find.byKey(const Key('adminSearch')), findsNothing);
      expect(find.byKey(const Key('adminUserPage')), findsNothing);
      expect(find.byKey(const Key('navLive')), findsOneWidget);
    }
  });

  testWidgets('a production build has no admin sign-in', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv(mode: AppMode.prod)),
          fakeBackendProvider.overrideWithValue(db),
          currentUserProvider.overrideWith((ref) => Stream.value(null)),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository(db)),
        ],
        child: const SoukLiveApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('devLoginAdmin')), findsNothing);
    // Even with an admin account signed in, there is no such page.
    final router = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    ).read(appRouterProvider);
    expect(
      router.configuration.routes.whereType<GoRoute>().map((r) => r.path),
      isNot(contains(AppRoutes.admin)),
    );
  });
}
