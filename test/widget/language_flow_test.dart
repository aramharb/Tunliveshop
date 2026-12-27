import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app_language.dart';
import 'package:souk_live/core/fake/fake_backend.dart';

import '../support/pump_app.dart';

class _MemoryLanguageStore implements LanguageStore {
  _MemoryLanguageStore([this.saved]);

  AppLanguage? saved;

  @override
  Future<AppLanguage?> read() async => saved;

  @override
  Future<void> write(AppLanguage language) async => saved = language;
}

class _BrokenLanguageStore implements LanguageStore {
  @override
  Future<AppLanguage?> read() => Future.error(StateError('no storage'));

  @override
  Future<void> write(AppLanguage language) =>
      Future.error(StateError('no storage'));
}

TextDirection _direction(WidgetTester tester) =>
    Directionality.of(tester.element(find.byKey(const Key('devLoginBuyer'))));

void main() {
  testWidgets('the language is picked at login, before entering the app', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final store = _MemoryLanguageStore();
    await pumpApp(
      tester,
      db,
      overrides: [languageStoreProvider.overrideWithValue(store)],
    );

    // First launch: Tounsi, left to right.
    expect(find.text('Marhbe bik fi FripiLive'), findsOneWidget);
    expect(_direction(tester), TextDirection.ltr);
    for (final language in AppLanguage.values) {
      expect(find.text(language.nativeName), findsOneWidget);
    }

    await tester.tap(find.byKey(const Key('language-fr')));
    await tester.pumpAndSettle();
    expect(find.text('Bienvenue sur FripiLive'), findsOneWidget);
    expect(store.saved, AppLanguage.french);

    await tester.tap(find.byKey(const Key('language-en')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to FripiLive'), findsOneWidget);

    // Arabic turns the app right to left.
    await tester.tap(find.byKey(const Key('language-ar')));
    await tester.pumpAndSettle();
    expect(find.text('مرحبًا بك في FripiLive'), findsOneWidget);
    expect(_direction(tester), TextDirection.rtl);
    expect(store.saved, AppLanguage.arabic);

    // The app opens in the chosen language.
    await tester.tap(find.byKey(const Key('devLoginBuyer')));
    await tester.pumpAndSettle();
    expect(find.text('الملف الشخصي'), findsOneWidget);
  });

  testWidgets('the language can be changed later in the profile', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final store = _MemoryLanguageStore(AppLanguage.french);
    await pumpApp(
      tester,
      db,
      overrides: [
        languageStoreProvider.overrideWithValue(store),
        savedLanguageProvider.overrideWithValue(AppLanguage.french),
      ],
    );
    // The saved choice is used from the first screen.
    expect(find.text('Bienvenue sur FripiLive'), findsOneWidget);
    await tester.tap(find.byKey(const Key('devLoginBuyer')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('languageTile')));
    expect(find.text('Français'), findsOneWidget);
    await tester.tap(find.byKey(const Key('languageTile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('languageOption-aeb')));
    await tester.pumpAndSettle();

    expect(store.saved, AppLanguage.tounsi);
    expect(find.text('O5rej'), findsOneWidget);
  });

  test('the saved language is read, with Tounsi when there is none', () async {
    expect(await readSavedLanguage(_MemoryLanguageStore()), AppLanguage.tounsi);
    expect(
      await readSavedLanguage(_MemoryLanguageStore(AppLanguage.english)),
      AppLanguage.english,
    );
    expect(await readSavedLanguage(_BrokenLanguageStore()), AppLanguage.tounsi);
    expect(AppLanguage.fromCode('xx'), AppLanguage.tounsi);
  });
}
