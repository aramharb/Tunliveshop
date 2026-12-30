import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';

import '../support/pump_app.dart';

List<String> _labels(WidgetTester tester) => tester
    .widget<NavigationBar>(find.byType(NavigationBar))
    .destinations
    .map((d) => (d as NavigationDestination).label)
    .toList();

void main() {
  testWidgets('buyer bar: Accueil, Live, Lawwej, Commandes, Profil', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false, nearBuyer: false);
    expect(_labels(tester), [
      'Accueil',
      'Live',
      'Lawwej',
      'Commandes',
      'Profil',
    ]);
    // Accueil shows products, no lives.
    expect(find.byKey(const Key('product-s5-1')), findsOneWidget);
    expect(find.byKey(const Key('liveFeed')), findsNothing);

    await tester.tap(find.text('Live'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('feedSearch')), findsOneWidget);
    expect(find.byKey(const Key('homeMessages')), findsOneWidget);
    expect(find.byKey(const Key('homeCategories')), findsOneWidget);
    expect(find.byKey(const Key('liveFeed')), findsOneWidget);
    expect(find.byKey(const Key('feedLive-l1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('feedMore')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('homeUpcoming')), findsOneWidget);
    await tester.tapAt(const Offset(20, 40));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lawwej'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchBar), findsOneWidget);
    await tester.tap(find.text('Commandes'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ordersActive')), findsOneWidget);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('switchToBuying')), findsNothing);
    expect(find.byKey(const Key('profileFollowingEmpty')), findsOneWidget);
    await tester.tap(find.byKey(const Key('saved')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('followingDiscover')), findsOneWidget);
  });

  testWidgets('seller bar: Hub, Stock, Go Live, Orders, Profile; switching '
      'to shop and back', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);
    expect(_labels(tester), ['Hub', 'Stock', 'Go Live', 'Commandes', 'Profil']);
    expect(find.byKey(const Key('myShop')), findsOneWidget);

    await tester.tap(find.text('Stock'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('newItem')), findsOneWidget);
    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('newLive')), findsOneWidget);
    await tester.tap(find.text('Commandes'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ordersByLive')), findsOneWidget);

    // The buyer's sellers and saved page are not on the seller's profile.
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('editProfile')), findsOneWidget);
    expect(find.byKey(const Key('profileFollowing')), findsNothing);
    expect(find.byKey(const Key('saved')), findsNothing);

    await tester.tap(find.text('Hub'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('switchToBuying')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('buyerBar')), findsOneWidget);
    expect(_labels(tester), [
      'Accueil',
      'Live',
      'Lawwej',
      'Commandes',
      'Profil',
    ]);
    await openLives(tester);
    expect(find.byKey(const Key('liveFeed')), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profileFollowing')), findsOneWidget);
    await scrollTo(tester, find.byKey(const Key('switchToSelling')));
    await tester.tap(find.byKey(const Key('switchToSelling')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sellerBar')), findsOneWidget);
    expect(find.byKey(const Key('myShop')), findsOneWidget);
  });
}
