import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Everything that can be tapped on the page in front, by a name that stays
/// the same each time the page is opened: the nearest key, then its texts.
/// Every Material button and tile is an [InkResponse] inside; plain
/// [GestureDetector]s are taken too. A sheet or menu hides the rest.
Map<String, Element> tappables(WidgetTester tester) {
  bool isTappable(Widget w) =>
      w is InkResponse && w.onTap != null ||
      w is GestureDetector && w.onTap != null;
  final all = find.byWidgetPredicate(isTappable).evaluate().where((e) {
    var inside = false;
    if (e.widget is GestureDetector) {
      e.visitAncestorElements((a) {
        inside = a.widget is InkResponse && isTappable(a.widget);
        return !inside;
      });
    }
    return !inside;
  }).toList();
  final popup = all.where((e) {
    final route = ModalRoute.of(e);
    return route is PopupRoute && route.isCurrent;
  }).toList();
  final names = <String, Element>{};
  for (final e in popup.isEmpty ? all : popup) {
    var key = _keyOf(e.widget);
    if (key == null) {
      e.visitAncestorElements((a) => (key = _keyOf(a.widget)) == null);
    }
    final texts = _texts(
      find.descendant(
        of: find.byElementPredicate((x) => identical(x, e)),
        matching: find.byType(RichText),
      ),
    );
    final base = '$key [${texts.join(', ')}]';
    var name = base;
    for (var n = 2; names.containsKey(name); n++) {
      name = '$base $n';
    }
    names[name] = e;
  }
  return names;
}

String? _keyOf(Widget w) =>
    w.key is ValueKey<String> ? (w.key! as ValueKey<String>).value : null;

/// Icons are letters of a private range: they are shown by their number.
List<String> _texts(Finder richTexts) => [
  for (final e in richTexts.evaluate())
    String.fromCharCodes([
      for (final rune in (e.widget as RichText).text.toPlainText().runes)
        if (rune >= 0xE000 && rune <= 0xF8FF || rune >= 0xF0000)
          ...'#${rune.toRadixString(16)}'.runes
        else
          rune,
    ]),
];

/// What the person sees: address, texts, icons, picked tab, open sheets.
String _look(WidgetTester tester) {
  final navigators = find.byType(Navigator);
  final router = navigators.evaluate().isEmpty
      ? null
      : GoRouter.maybeOf(tester.element(navigators.last));
  return [
    router?.state.uri,
    for (final bar in tester.widgetList<NavigationBar>(
      find.byType(NavigationBar),
    ))
      bar.selectedIndex,
    find.byType(ModalBarrier).evaluate().length,
    ..._texts(find.byType(RichText)),
  ].join('\n');
}

/// Opens the page again for each tappable thing on it, taps it on a small
/// phone, and returns the ones after which nothing looks different. [open]
/// must start from scratch. [checked] receives every name.
Future<List<String>> deadTappables(
  WidgetTester tester,
  Future<void> Function() open, {
  bool Function(String name)? except,
  List<String>? checked,
}) async {
  WidgetController.hitTestWarningShouldBeFatal = true;
  addTearDown(() => WidgetController.hitTestWarningShouldBeFatal = false);

  Future<void> resize(Size size) async {
    tester.view.physicalSize = size;
    await tester.pumpAndSettle();
  }

  await open();
  // Tall enough to build every row at once.
  await resize(const Size(1080, 18000));
  final names = [
    for (final name in tappables(tester).keys)
      if (!(except?.call(name) ?? false)) name,
  ];
  final dead = <String>[];
  for (final name in names) {
    checked?.add(name);
    await open();
    await resize(const Size(1080, 1920));
    for (var i = 0; tappables(tester)[name] == null; i++) {
      if (i == 80) fail('$name cannot be reached on a small phone');
      await tester.drag(_mainList(tester), const Offset(0, -200));
      await tester.pumpAndSettle();
    }
    await Scrollable.ensureVisible(tappables(tester)[name]!, alignment: 0.5);
    await tester.pumpAndSettle();
    final target = tappables(tester)[name]!;
    final before = _look(tester);
    await tester.tap(find.byElementPredicate((e) => identical(e, target)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: name);
    if (_look(tester) == before) dead.add(name);
  }
  return dead;
}

/// The list that scrolls up and down on the page in front.
Finder _mainList(WidgetTester tester) => find
    .byWidgetPredicate(
      (w) =>
          w is Scrollable &&
          axisDirectionToAxis(w.axisDirection) == Axis.vertical,
    )
    .last;
