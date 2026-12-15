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
  testWidgets('buyer bar: Home, Discover, Following, Orders, Profile', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    expect(_labels(tester), [
      'Accueil',
      'Lawwej',
      'Nitba3',
      'Commandes',
      'Profil',
    ]);
    expect(find.byKey(const Key('homeLiveNow')), findsOneWidget);
    expect(find.byKey(const Key('live-l1')), findsOneWidget);

    await tester.tap(find.text('Lawwej'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchBar), findsOneWidget);
    await tester.tap(find.text('Nitba3'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('followingDiscover')), findsOneWidget);
    await tester.tap(find.text('Commandes'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ordersActive')), findsOneWidget);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('switchToBuying')), findsNothing);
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

    await tester.tap(find.text('Hub'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('switchToBuying')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('buyerBar')), findsOneWidget);
    expect(find.byKey(const Key('homeLiveNow')), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('switchToSelling')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sellerBar')), findsOneWidget);
    expect(find.byKey(const Key('myShop')), findsOneWidget);
  });
}
