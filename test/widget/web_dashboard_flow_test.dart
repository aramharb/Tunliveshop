import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/web_dashboard.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/auth/domain/app_user.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/studio/presentation/studio_screen.dart';

import '../support/pump_app.dart';

Future<void> _wide(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(1440, 900)
    ..devicePixelRatio = 1;
  await tester.pumpAndSettle();
}

void main() {
  test('web redirects: buyers to the phone page, sellers to the Hub', () {
    const buyer = AppUser(id: 'b1', displayName: 'B');
    const seller = AppUser(id: 's1', displayName: 'S', isSeller: true);
    expect(
      authRedirect(buyer, AppRoutes.discovery, web: true),
      AppRoutes.webSellersOnly,
    );
    expect(authRedirect(buyer, AppRoutes.webSellersOnly, web: true), isNull);
    expect(
      authRedirect(seller, AppRoutes.discovery, web: true),
      AppRoutes.studio,
    );
    for (final buyerPage in [AppRoutes.lives, AppRoutes.saved]) {
      expect(authRedirect(seller, buyerPage, web: true), AppRoutes.studio);
    }
    expect(authRedirect(seller, AppRoutes.login, web: true), AppRoutes.studio);
    expect(authRedirect(seller, AppRoutes.inventory, web: true), isNull);
    expect(authRedirect(null, AppRoutes.studio, web: true), AppRoutes.login);
    expect(authRedirect(buyer, AppRoutes.webSellersOnly), AppRoutes.discovery);
  });

  testWidgets('a buyer on the web is sent to the phone apps', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(
      tester,
      db,
      signInAsSeller: false,
      overrides: [webDashboardProvider.overrideWithValue(true)],
    );
    expect(find.byKey(const Key('webSellersOnly')), findsOneWidget);
    await tester.tap(find.byKey(const Key('webSignOut')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('devLoginSeller')), findsOneWidget);
  });

  testWidgets('a seller plans on the web and runs the live as controls', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(
      tester,
      db,
      signInAsSeller: true,
      overrides: [webDashboardProvider.overrideWithValue(true)],
    );
    await _wide(tester);

    expect(find.byType(StudioScreen), findsOneWidget);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('switchToBuying')), findsNothing);

    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newLive')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('newLiveTitle')), 'Web');
    await scrollTo(tester, find.byKey(const Key('newLiveCreate')));
    await tester.tap(find.byKey(const Key('newLiveCreate')));
    await tester.pumpAndSettle();

    // The phone goes live; the web has no camera button.
    expect(find.byKey(const Key('webGoLiveNote')), findsOneWidget);
    expect(find.byKey(const Key('goLive')), findsNothing);

    final live = db.lives.values.singleWhere((l) => l.sellerId == 's1');
    await FakeLiveRepository(db).startLive(live.id);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kammel'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('controlsBanner')), findsOneWidget);
  });
}
