import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/discovery/presentation/for_you_providers.dart';
import 'package:souk_live/features/discovery/presentation/market_product_card.dart';
import 'package:souk_live/features/discovery/presentation/market_view_model.dart';
import 'package:souk_live/features/discovery/presentation/product_photo.dart';
import 'package:souk_live/features/discovery/presentation/rotating_product_photo.dart';

import '../support/pump_app.dart';

Finder _key(String key) => find.byKey(Key(key));

const _long = Duration(seconds: 11);

/// P4-14: the photos of a product of the Accueil change by themselves.
void main() {
  late FakeBackend db;
  late Directory dir;

  setUp(() {
    db = FakeBackend(latency: Duration.zero);
    dir = Directory.systemTemp.createTempSync('market_photos');
  });
  tearDown(() async {
    await db.dispose();
    dir.deleteSync(recursive: true);
  });

  ImageProvider image(WidgetTester tester, String path) =>
      ProductPhoto.imageFor(
        tester.element(_key('product-s5-1')),
        path,
        tester.getSize(_key('product-s5-1')).width,
      )!;

  bool requested(WidgetTester tester, String path) {
    late Object key;
    image(
      tester,
      path,
    ).obtainKey(ImageConfiguration.empty).then((k) => key = k);
    return imageCache.containsKey(key);
  }

  /// Writes [names] as pictures and, unless [warm] is off, loads them, so the
  /// test clock never waits for the disk.
  Future<List<String>> pictures(
    WidgetTester tester,
    List<String> names, {
    bool warm = true,
  }) async {
    final paths = [for (final n in names) '${dir.path}/$n.png'];
    final context = tester.element(_key('product-s5-1'));
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawColor(Colors.teal, BlendMode.src);
      final picture = await recorder.endRecording().toImage(4, 4);
      final bytes = await picture.toByteData(format: ui.ImageByteFormat.png);
      for (final path in paths) {
        File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
        if (warm && context.mounted) {
          await precacheImage(image(tester, path), context);
        }
      }
    });
    return paths;
  }

  /// Gives products their photos and reloads the feed: the squares start.
  Future<void> show(
    WidgetTester tester,
    Map<String, List<String>> photos,
  ) async {
    photos.forEach(
      (id, urls) => db.items[id] = db.items[id]!.copyWith(photoUrls: urls),
    );
    final container = ProviderScope.containerOf(
      tester.element(_key('product-s5-1')),
    );
    await container.read(marketViewModelProvider.notifier).refresh();
    await tester.pump();
    await tester.pump();
  }

  /// The photo on top, as "a" for `.../a.png`.
  String? shown(WidgetTester tester, [String id = 's5-1']) => tester
      .widgetList<ProductPhoto>(
        find.descendant(
          of: find.byKey(Key('product-$id'), skipOffstage: false),
          matching: find.byType(ProductPhoto, skipOffstage: false),
          skipOffstage: false,
        ),
      )
      .last
      .url
      ?.split('/')
      .last
      .split('.')
      .first;

  /// Lets [time] pass in small steps and returns the photos seen.
  Future<List<String?>> watch(
    WidgetTester tester,
    Duration time, [
    String id = 's5-1',
  ]) async {
    final seen = [shown(tester, id)];
    const step = Duration(milliseconds: 100);
    for (var t = Duration.zero; t < time; t += step) {
      await tester.pump(step);
      final now = shown(tester, id);
      if (now != seen.last) seen.add(now);
    }
    return seen;
  }

  Future<void> start(WidgetTester tester) => pumpApp(
    tester,
    db,
    signInAsSeller: false,
    nearBuyer: false,
    // The grid alone; "Lik inti" has its own tests.
    overrides: [forYouProductsProvider.overrideWith((ref) async => const [])],
  );

  testWidgets('1, 2, 3, then 1 again', (tester) async {
    await start(tester);
    await show(tester, {
      's5-1': await pictures(tester, ['a', 'b', 'c']),
    });
    expect(await watch(tester, _long), ['a', 'b', 'c', 'a', 'b']);
  });

  testWidgets('one photo never changes', (tester) async {
    await start(tester);
    await show(tester, {
      's5-1': await pictures(tester, ['only']),
    });
    expect(await watch(tester, _long), ['only']);
  });

  testWidgets('only the photo is rebuilt, and the next one is loaded just '
      'before', (tester) async {
    await start(tester);
    final all = await pictures(tester, ['a', 'b', 'c'], warm: false);
    await show(tester, {'s5-1': all});
    await tester.pump(const Duration(seconds: 1));
    expect(requested(tester, all[0]), isTrue);
    expect(requested(tester, all[1]), isFalse);
    final rebuilt = <Type>{};
    debugOnRebuildDirtyWidget = (e, _) => rebuilt.add(e.widget.runtimeType);
    await tester.pump(const Duration(seconds: 1));
    expect(requested(tester, all[1]), isTrue);
    expect(requested(tester, all[2]), isFalse);
    for (var i = 0; i < 50 && shown(tester) == 'a'; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    debugOnRebuildDirtyWidget = null;
    expect(shown(tester), 'b');
    expect(rebuilt, contains(RotatingProductPhoto));
    expect(rebuilt, isNot(contains(MarketProductCard)));
  });

  testWidgets('two squares never change at the same instant', (tester) async {
    await start(tester);
    final all = await pictures(tester, ['a', 'b', 'c']);
    const ids = ['s5-1', 's5-2', 's5-3', 's5-4'];
    await show(tester, {for (final id in ids) id: all});
    final before = {for (final id in ids) id: shown(tester, id)};
    final changes = {for (final id in ids) id: 0};
    for (var t = 0; t < 12000; t += 50) {
      await tester.pump(const Duration(milliseconds: 50));
      final changed = [
        for (final id in ids)
          if (shown(tester, id) != before[id]) id,
      ];
      expect(changed.length, lessThanOrEqualTo(1), reason: '$changed at $t');
      for (final id in changed) {
        before[id] = shown(tester, id);
        changes[id] = changes[id]! + 1;
      }
    }
    expect(changes.values, everyElement(greaterThanOrEqualTo(3)));
    // The same for a whole screen of a tablet.
    final waits = {
      for (var i = 0; i < 40; i++)
        RotatingProductPhoto.firstWait(i).inMilliseconds,
    };
    expect(waits, hasLength(40));
  });

  testWidgets('still behind another tab or page, going on afterwards', (
    tester,
  ) async {
    await start(tester);
    await show(tester, {
      's5-1': await pictures(tester, ['a', 'b', 'c']),
    });
    await tester.tap(_key('navLive'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(await watch(tester, _long), ['a']);
    await tester.tap(find.text('Accueil'));
    await tester.pump();
    expect(await watch(tester, const Duration(seconds: 2)), ['a', 'b']);

    // The product page covers the feed.
    await tester.tap(_key('product-s5-1'));
    await tester.pumpAndSettle();
    final under = shown(tester);
    expect(await watch(tester, _long), [under]);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect((await watch(tester, _long)).length, greaterThan(3));
  });

  testWidgets('still in the background', (tester) async {
    await start(tester);
    await show(tester, {
      's5-1': await pictures(tester, ['a', 'b', 'c']),
    });
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(await watch(tester, _long), ['a']);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    // Nothing had changed out of sight.
    expect(shown(tester), 'a');
    expect(await watch(tester, const Duration(seconds: 2)), ['a', 'b']);
  });

  testWidgets('still while scrolled out of view, though kept ready', (
    tester,
  ) async {
    await start(tester);
    final all = await pictures(tester, ['a', 'b', 'c']);
    await show(tester, {'s5-1': all, 's5-3': all});
    final position = tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(RefreshIndicator),
            matching: find.byType(Scrollable),
          ),
        )
        .position;
    position.jumpTo(tester.getSize(_key('product-s5-1')).height);
    await tester.pump();
    final seen = <String?>{};
    for (var i = 0; i < 110; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      seen.add(shown(tester, 's5-3'));
      expect(shown(tester), 'a');
    }
    expect(seen, {'a', 'b', 'c'});
    position.jumpTo(0);
    await tester.pump();
    expect((await watch(tester, _long)).length, greaterThan(3));
  });

  for (final (name, features) in [
    ('Android', const FakeAccessibilityFeatures(disableAnimations: true)),
    ('iOS', const FakeAccessibilityFeatures(reduceMotion: true)),
  ]) {
    testWidgets('reduce motion ($name): the first photo stays', (tester) async {
      await start(tester);
      await show(tester, {
        's5-1': await pictures(tester, ['a', 'b', 'c']),
      });
      expect(await watch(tester, const Duration(seconds: 2)), ['a', 'b']);
      tester.platformDispatcher.accessibilityFeaturesTestValue = features;
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(await watch(tester, _long), ['a']);
    });
  }

  testWidgets('a photo that does not load is skipped without the empty icon', (
    tester,
  ) async {
    await start(tester);
    final good = await pictures(tester, ['a', 'c']);
    await show(tester, {
      's5-1': [good[0], '${dir.path}/missing.png', good[1]],
    });
    final seen = <String?>[shown(tester)];
    final icon = find.descendant(
      of: _key('product-s5-1'),
      matching: find.byIcon(Icons.image_outlined),
    );
    for (var i = 0; i < 130; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      // Lets the disk answer that the file is missing.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2)),
      );
      expect(icon, findsNothing);
      if (shown(tester) != seen.last) seen.add(shown(tester));
    }
    expect(seen.take(3), ['a', 'c', 'a']);
  });

  testWidgets('nothing left running once Accueil is closed', (tester) async {
    await start(tester);
    await show(tester, {
      's5-1': await pictures(tester, ['a', 'b', 'c']),
    });
    expect(await watch(tester, const Duration(seconds: 2)), ['a', 'b']);
    await ProviderScope.containerOf(tester.element(_key('product-s5-1')))
        .read(authRepositoryProvider)
        .signOut();
    await tester.pumpAndSettle();
    expect(
      find.byType(RotatingProductPhoto, skipOffstage: false),
      findsNothing,
    );
    // The test fails by itself if a timer is still waiting at the end.
    await tester.pump(_long);
  });
}
