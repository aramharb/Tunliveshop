import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app_language.dart';
import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/page.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/discovery/domain/text_match.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/social/domain/social.dart';

import '../support/pump_app.dart';

/// Lives cannot be searched, products can.
class _NoLives extends FakeLiveRepository {
  _NoLives(super.db);

  @override
  Future<Result<PageResult<LiveSession>>> search(
    LiveFilter filter, {
    WordLabels labels = const {},
  }) async => const Err(NetworkFailure());
}

/// Products cannot be searched, lives can.
class _NoProducts extends FakeLiveRepository {
  _NoProducts(super.db);

  @override
  Future<Result<PageResult<SellerItem>>> searchProducts(
    LiveFilter filter, {
    WordLabels labels = const {},
  }) async => const Err(NetworkFailure());
}

Finder _k(String key) => find.byKey(Key(key));

Future<FakeBackend> _start(
  WidgetTester tester, {
  required bool asSeller,
  AppLanguage language = AppLanguage.tounsi,
  List<Override> overrides = const [],
}) async {
  final db = FakeBackend(latency: Duration.zero);
  addTearDown(db.dispose);
  await pumpApp(
    tester,
    db,
    nearBuyer: false,
    signInAsSeller: asSeller,
    overrides: [
      savedLanguageProvider.overrideWithValue(language),
      ...overrides,
    ],
  );
  return db;
}

Future<void> _open(WidgetTester tester, String path) async {
  GoRouter.of(tester.element(find.byType(Scaffold).last)).go(path);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await scrollTo(tester, _k(key));
  await tester.tap(_k(key));
  await tester.pumpAndSettle();
}

Future<void> _search(WidgetTester tester, String words) async {
  await tester.enterText(_k('discoverySearch'), words);
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pumpAndSettle();
}

bool _ticked(WidgetTester tester, String tag) => tester
    .widget<FilterChip>(
      find.descendant(of: _k('tag-$tag'), matching: find.byType(FilterChip)),
    )
    .selected;

bool _enabled(WidgetTester tester, String tag) =>
    tester
        .widget<FilterChip>(
          find.descendant(
            of: _k('tag-$tag'),
            matching: find.byType(FilterChip),
          ),
        )
        .onSelected !=
    null;

void main() {
  testWidgets('a product under Mrawel with ticked tags is kept as is', (
    tester,
  ) async {
    final db = await _start(tester, asSeller: true);
    await _open(tester, AppRoutes.newItem);
    await tester.enterText(_k('itemTitle'), 'Article zz');
    await tester.enterText(_k('itemPrice'), '35');
    await _tap(tester, 'itemCategory');
    await tester.enterText(_k('categoryPickerSearch'), 'pantalon');
    await tester.pumpAndSettle();
    expect(_k('pickGroup-dar'), findsNothing);
    await tester.tap(_k('pickCategory-hwayej.mrawel'));
    await tester.pumpAndSettle();
    expect(find.text('7wayej · Mrawel'), findsOneWidget);
    for (final tag in ['nsa', 'coton', 'sif']) {
      await _tap(tester, 'tag-$tag');
    }
    expect(find.text('3/10'), findsOneWidget);
    await _tap(tester, 'saveItem');

    final item = db.items.values.singleWhere((i) => i.title == 'Article zz');
    expect(item.category, 'hwayej.mrawel');
    expect(item.tags, ['nsa', 'coton', 'sif']);

    await _open(tester, AppRoutes.editItemFor(item.id));
    expect(find.text('7wayej · Mrawel'), findsOneWidget);
    expect(find.text('3/10'), findsOneWidget);
    for (final tag in ['nsa', 'coton', 'sif']) {
      expect(_ticked(tester, tag), isTrue, reason: tag);
    }
    expect(_ticked(tester, 'souf'), isFalse);

    // Ten at most: the others are greyed out until one is unticked.
    for (final tag in [
      'souf', 'jeld', 'hrir', 'lin', 'denim', 'velours', 'chic', //
    ]) {
      await _tap(tester, 'tag-$tag');
    }
    expect(find.text('10/10'), findsOneWidget);
    expect(_enabled(tester, 'casual'), isFalse);
    await _tap(tester, 'tag-casual');
    expect(_ticked(tester, 'casual'), isFalse);
    await _tap(tester, 'tag-chic');
    expect(_enabled(tester, 'casual'), isTrue);

    // Season tags do not fit electronics, but a ticked one is not lost.
    await _tap(tester, 'itemCategory');
    await tester.enterText(_k('categoryPickerSearch'), 'wxv');
    await tester.pumpAndSettle();
    expect(find.text('Mal9ina 7atta categorie'), findsOneWidget);
    await tester.enterText(_k('categoryPickerSearch'), 'telephone');
    await tester.pumpAndSettle();
    await tester.tap(_k('pickCategory-electronique.telephone'));
    await tester.pumpAndSettle();
    expect(_k('tag-chta'), findsNothing);
    expect(_ticked(tester, 'sif'), isTrue);
    expect(find.text('9/10'), findsOneWidget);
    await _tap(tester, 'tag-sif');
    expect(_ticked(tester, 'sif'), isFalse);
    expect(find.text('8/10'), findsOneWidget);
  });

  testWidgets('saving from the bottom of the form shows the missing title', (
    tester,
  ) async {
    await _start(tester, asSeller: true);
    await _open(tester, AppRoutes.newItem);
    await _tap(tester, 'saveItem');
    expect(_k('itemTitle').hitTestable(), findsOneWidget);
  });

  testWidgets('a live with an old typed tag: ticked, then removed', (
    tester,
  ) async {
    final db = await _start(tester, asSeller: true);
    db.addLive(
      LiveSession(
        id: 'mine',
        sellerId: 's1',
        title: 'Fripe el sebt',
        category: 'hwayej',
        status: LiveStatus.scheduled,
        scheduledAt: DateTime.now().add(const Duration(days: 1)),
        tags: ['fripe', 'my old tag'],
      ),
    );
    await _open(tester, AppRoutes.editLiveFor('mine'));
    expect(find.text('my old tag'), findsOneWidget);
    expect(_ticked(tester, 'my old tag'), isTrue);
    expect(_ticked(tester, 'fripe'), isTrue);
    await _tap(tester, 'tag-my old tag');
    expect(_ticked(tester, 'my old tag'), isFalse);
    await _tap(tester, 'newLiveCreate');
    expect(db.lives['mine']!.tags, ['fripe']);
  });

  testWidgets('buyer: groups, leaves, removable filters and products', (
    tester,
  ) async {
    final db = await _start(tester, asSeller: false);
    await _open(tester, AppRoutes.discover);
    expect(_k('productStrip'), findsNothing);

    await tester.tap(_k('groupCategory-hwayej'));
    await tester.pumpAndSettle();
    for (final id in ['s1-2', 's1-1']) {
      await tester.scrollUntilVisible(
        _k('product-$id'),
        100,
        scrollable: find.descendant(
          of: _k('productStrip'),
          matching: find.byType(Scrollable),
        ),
      );
      expect(_k('product-$id'), findsOneWidget);
    }
    // No live shows clothes: the products still do.
    expect(_k('live-l1'), findsNothing);
    expect(find.text('Mafamma 7atta live taw'), findsOneWidget);

    await tester.tap(_k('leafCategory-hwayej.robe'));
    await tester.pumpAndSettle();
    expect(_k('product-s1-1'), findsOneWidget);
    expect(_k('product-s1-2'), findsNothing);

    await tester.tap(_k('activeFilter-category'));
    await tester.pumpAndSettle();
    expect(_k('productStrip'), findsNothing);
    expect(_k('live-l1'), findsOneWidget);

    // The full list of categories.
    await tester.tap(_k('openCategoryPicker'));
    await tester.pumpAndSettle();
    await tester.tap(_k('pickGroup-sbabet'));
    await tester.pumpAndSettle();
    await tester.tap(_k('pickCategory-sbabet'));
    await tester.pumpAndSettle();
    expect(_k('live-l1'), findsOneWidget);
    expect(_k('live-l2'), findsNothing);

    // Tags in the sheet, then in the chips.
    await tester.tap(_k('discoveryFilters'));
    await tester.pumpAndSettle();
    await _tap(tester, 'tag-chta');
    await tester.tap(_k('filterApply'));
    await tester.pumpAndSettle();
    expect(_k('product-s2-3'), findsOneWidget);
    expect(_k('product-s2-2'), findsNothing);
    expect(_k('activeFilter-tag-chta'), findsOneWidget);

    // Saved with its tag, and opened again from it.
    await tester.tap(_k('saveSearch'));
    await tester.pumpAndSettle();
    expect(find.text('Sbabet · Chta'), findsOneWidget);
    await tester.tap(_k('saveSearchConfirm'));
    await tester.pumpAndSettle();
    final SavedSearch saved = db.savedSearches.values.single;
    expect(saved.filter.tags, ['chta']);
    expect(saved.filter.category, 'sbabet');

    await tester.tap(_k('activeFilter-tag-chta'));
    await tester.pumpAndSettle();
    expect(_k('product-s2-2'), findsOneWidget);
    await tester.tap(_k('groupCategory-all'));
    await tester.pumpAndSettle();
    await _open(tester, AppRoutes.saved);
    await tester.scrollUntilVisible(
      find.text('Sbabet · Chta'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Sbabet · Chta'));
    await tester.pumpAndSettle();
    expect(_k('activeFilter-tag-chta'), findsOneWidget);
    expect(_k('product-s2-3'), findsOneWidget);

    // A product opens its page.
    await tester.tap(_k('product-s2-3'));
    await tester.pumpAndSettle();
    expect(_k('productPage'), findsOneWidget);
  });

  testWidgets('words in another language find products', (tester) async {
    await _start(tester, asSeller: false);
    await _open(tester, AppRoutes.discover);
    await _search(tester, 'dresses');
    expect(_k('product-s1-1'), findsOneWidget);
    expect(_k('product-s1-2'), findsNothing);
    await _search(tester, '');
    expect(_k('productStrip'), findsNothing);
  });

  testWidgets('one list failing leaves the other', (tester) async {
    await _start(
      tester,
      asSeller: false,
      overrides: [
        liveRepositoryProvider.overrideWith(
          (ref) => _NoLives(ref.watch(fakeBackendProvider)),
        ),
      ],
    );
    await _open(tester, AppRoutes.discover);
    await _search(tester, 'robe');
    expect(_k('product-s1-1'), findsOneWidget);
    expect(find.byType(TextButton), findsOneWidget); // retry the lives
  });

  testWidgets('products failing leaves the lives', (tester) async {
    await _start(
      tester,
      asSeller: false,
      overrides: [
        liveRepositoryProvider.overrideWith(
          (ref) => _NoProducts(ref.watch(fakeBackendProvider)),
        ),
      ],
    );
    await _open(tester, AppRoutes.discover);
    await _search(tester, 'sbadri');
    expect(_k('live-l1'), findsOneWidget);
    expect(_k('retryProducts'), findsOneWidget);
  });

  testWidgets('more products load while scrolling the strip', (tester) async {
    final db = await _start(tester, asSeller: false);
    for (var i = 0; i < 25; i++) {
      db.items['z$i'] = db.items['s2-1']!.copyWith(id: 'z$i', title: 'Zz $i');
    }
    await _open(tester, AppRoutes.discover);
    await _search(tester, 'zz');
    await tester.scrollUntilVisible(
      _k('product-z0'),
      400,
      scrollable: find.descendant(
        of: _k('productStrip'),
        matching: find.byType(Scrollable),
      ),
    );
    expect(_k('product-z0'), findsOneWidget);
  });

  // 360 dp wide on a short phone; an overflow fails the test by itself.
  for (final language in AppLanguage.values) {
    bool ordered(WidgetTester tester, String a, String b) =>
        (tester.getCenter(_k(a)).dx > tester.getCenter(_k(b)).dx) ==
        (language == AppLanguage.arabic);

    testWidgets('picker and tags fit in ${language.name}', (tester) async {
      await _start(tester, asSeller: true, language: language);
      tester.view.physicalSize = const Size(1080, 1920);
      await tester.pumpAndSettle();

      await _open(tester, AppRoutes.newItem);
      await scrollTo(tester, _k('tag-nsa'));
      expect(ordered(tester, 'tag-nsa', 'tag-rjel'), isTrue);
      await _tap(tester, 'itemCategory');
      final list = find.descendant(
        of: _k('categoryPickerList'),
        matching: find.byType(Scrollable),
      );
      for (final group in ['sghar', 'ktob', 'artisanat']) {
        await tester.scrollUntilVisible(
          _k('pickGroup-$group'),
          150,
          scrollable: list,
        );
        await tester.ensureVisible(_k('pickGroup-$group'));
        await tester.pumpAndSettle();
        await tester.tap(_k('pickGroup-$group'));
        await tester.pumpAndSettle();
      }
      // With the keyboard open.
      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      await tester.pumpAndSettle();
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.ensureVisible(_k('pickCategory-artisanat.fokhar'));
      await tester.pumpAndSettle();
      await tester.tap(_k('pickCategory-artisanat.fokhar'));
      await tester.pumpAndSettle();
      expect(_k('tag-sif'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('chips and products fit in ${language.name}', (tester) async {
      await _start(tester, asSeller: false, language: language);
      tester.view.physicalSize = const Size(1080, 1920);
      await _open(tester, AppRoutes.discover);
      await tester.tap(_k('groupCategory-hwayej'));
      await tester.pumpAndSettle();
      expect(
        ordered(tester, 'groupCategory-all', 'groupCategory-hwayej'),
        isTrue,
      );
      expect(
        ordered(tester, 'leafCategory-hwayej', 'leafCategory-hwayej.robe'),
        isTrue,
      );
      expect(ordered(tester, 'product-s6-2', 'product-s6-1'), isTrue);
      await tester.tap(_k('discoveryFilters'));
      await tester.pumpAndSettle();
      await _tap(tester, 'tag-nsa');
      await _tap(tester, 'tag-coton');
      await tester.tap(_k('filterApply'));
      await tester.pumpAndSettle();
      expect(_k('product-s1-1'), findsOneWidget);
      // Large text.
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
