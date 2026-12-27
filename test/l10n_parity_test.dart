import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/app/app_language.dart';

Map<String, dynamic> _arb(String code) =>
    jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
        as Map<String, dynamic>;

/// Names used as `{name}` or `{name, plural, ...}`. Plural cases such as
/// `=1{...}` or `other{...}` are skipped, since a letter or digit comes
/// right before their brace.
Set<String> _placeholders(String text) =>
    RegExp(r'(?<![=\w])\{(\w+)(?=[,}])')
        .allMatches(text)
        .map((m) => m.group(1)!)
        .toSet();

void main() {
  final template = _arb('aeb');
  // The voice recognition test screen (P4-10) is only in voice test builds
  // and is not translated yet: it shows in Tounsi in every language.
  final keys = template.keys
      .where((k) => !k.startsWith('@') && !k.startsWith('voice'))
      .toList();

  test('every language has a text file', () {
    for (final language in AppLanguage.values) {
      expect(
        File('lib/l10n/app_${language.code}.arb').existsSync(),
        isTrue,
        reason: language.name,
      );
    }
  });

  for (final language in AppLanguage.values.where(
    (l) => l != AppLanguage.tounsi,
  )) {
    group(language.nativeName, () {
      final arb = _arb(language.code);

      test('has the same texts, in the same order, as Tounsi', () {
        expect(arb['@@locale'], language.code);
        expect(arb.keys.where((k) => !k.startsWith('@')).toList(), keys);
      });

      test('no text is empty', () {
        for (final key in keys) {
          expect((arb[key] as String).trim(), isNotEmpty, reason: key);
        }
      });

      test('keeps the same placeholders and plurals', () {
        for (final key in keys) {
          final tounsi = template[key] as String;
          final text = arb[key] as String;
          expect(_placeholders(text), _placeholders(tounsi), reason: key);
          expect(
            text.contains(', plural,'),
            tounsi.contains(', plural,'),
            reason: key,
          );
          expect(
            '{'.allMatches(text).length,
            '}'.allMatches(text).length,
            reason: key,
          );
        }
      });
    });
  }
}
