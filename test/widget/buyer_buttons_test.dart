import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app_language.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/social/domain/social.dart';

import '../support/pump_app.dart';
import '../support/tappables.dart';

/// A buyer who follows sellers and kept things of every kind.
FakeBackend _busyBuyer() {
  final db = FakeBackend(latency: Duration.zero);
  final now = db.clock();
  db.follows['b1'] = {'s2', 's4'};
  db.lives['l9'] = db.lives['l1']!.copyWith(
    id: 'l9',
    title: 'Live 9dim',
    status: LiveStatus.ended,
  );
  db.liveOrder['l9'] = 9;
  db.items['s3-1'] = db.items['s3-1']!.copyWith(stock: 0);
  db.items['s3-2'] = db.items['s3-2']!.copyWith(status: ItemStatus.inactive);
  for (final (item, live) in [
    ('s2-2', null),
    ('s3-1', null),
    ('s3-2', null),
    (null, 'l3'),
    (null, 'l9'),
  ]) {
    db.bookmarks.add(
      Bookmark(userId: 'b1', itemId: item, liveId: live, createdAt: now),
    );
  }
  db.savedSearches['q1'] = SavedSearch(
    id: 'q1',
    userId: 'b1',
    name: 'sbadri',
    filter: const LiveFilter(query: 'sbadri'),
    createdAt: now,
  );
  return db;
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

Future<void> _go(WidgetTester tester, String path) async {
  GoRouter.of(tester.element(find.byKey(const Key('buyerBar')))).go(path);
  await tester.pumpAndSettle();
}

bool _isCurrentTab(WidgetTester tester, String button) {
  final bars = tester.widgetList<NavigationBar>(find.byType(NavigationBar));
  if (bars.isEmpty) return false;
  final bar = bars.first;
  final tab = bar.destinations[bar.selectedIndex] as NavigationDestination;
  return button.endsWith(', ${tab.label}]') && button.contains('[#');
}

/// P4-14: every button of the buyer pages does something. New buttons are
/// found by themselves.
void main() {
  testWidgets('the check finds a button that does nothing', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 3;
    var on = false;
    final dead = await deadTappables(tester, () async {
      await tester.pumpWidget(const SizedBox());
      on = false;
      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: Column(
                children: [
                  TextButton(
                    onPressed: () => setState(() => on = !on),
                    child: Text(on ? 'on' : 'off'),
                  ),
                  FilledButton(onPressed: () {}, child: const Text('dead')),
                  GestureDetector(onTap: () {}, child: const Text('dead too')),
                ],
              ),
            ),
          ),
        ),
      );
    });
    expect(dead, ['null [dead]', 'null [dead too]']);
  });

  final pages = <String, Future<void> Function(WidgetTester)>{
    'Accueil': (t) async {},
    'the three-line menu': (t) => _tap(t, 'marketMenu'),
    'the category sheet': (t) => _tap(t, 'marketMore'),
    'the governorate sheet': (t) => _tap(t, 'marketPin'),
    'the "..." menu': (t) => _tap(t, 'marketOptions'),
    'Live': (t) => _tap(t, 'navLive'),
    'the product page': (t) => _go(t, AppRoutes.productFor('s6-1')),
    'a shop page': (t) => _go(t, AppRoutes.shopFor('s2')),
    'about a shop': (t) async {
      await _go(t, AppRoutes.shopFor('s2'));
      await _tap(t, 'shopTabAbout');
    },
    'the profile': (t) => _go(t, AppRoutes.profile),
    'the saved page': (t) => _go(t, AppRoutes.saved),
  };
  for (final language in [AppLanguage.tounsi, AppLanguage.arabic]) {
    for (final MapEntry(key: name, value: openPage) in pages.entries) {
      testWidgets('$name: every button does something (${language.code})', (
        tester,
      ) async {
        FakeBackend? db;
        addTearDown(() => db?.dispose());
        final checked = <String>[];
        final dead = await deadTappables(
          tester,
          () async {
            await tester.pumpWidget(const SizedBox());
            await db?.dispose();
            db = _busyBuyer();
            await pumpApp(
              tester,
              db!,
              signInAsSeller: false,
              overrides: [savedLanguageProvider.overrideWithValue(language)],
            );
            await openPage(tester);
          },
          checked: checked,
          // Already there: the picked tab of the bar and the picked pill.
          except: (button) =>
              _isCurrentTab(tester, button) ||
              name == 'Accueil' && button.startsWith('marketDiscover ') ||
              name == 'Live' && button.startsWith('feedCategory-all ') ||
              // The heart floats up and is gone once things settle;
              // chat_flow_test checks that it counts.
              name == 'Live' && button.startsWith('react-heart ') ||
              // The open tab, and the share sheet of the phone.
              name == 'a shop page' && button.startsWith('shopPage [') ||
              name == 'about a shop' && button.startsWith('shopPage [') ||
              button.startsWith('shareShop '),
        );
        expect(dead, isEmpty);
        expect(checked, isNotEmpty);
        // The last button may have opened a live, which takes a moment to join.
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
