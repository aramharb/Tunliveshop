import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/features/voice/domain/french_numbers.dart';
import 'package:souk_live/features/voice/domain/voice_command.dart';

/// The whole of [text] as one number, or null.
int? number(String text) {
  final words = splitSpeech(text);
  final read = readNumber(words, 0);
  return read != null && read.end == words.length ? read.value : null;
}

VoiceCommand? heard(String text, {bool cardShowing = false}) =>
    switch (parseVoiceCommand(text, cardShowing: cardShowing)) {
      VoiceHeard(:final command) => command,
      VoiceNothing() || VoiceUnclear() => null,
    };

VoiceCommand product(int code, [int? price, int? quantity]) =>
    VoiceCommand.product(code: code, priceMillimes: price, quantity: quantity);

/// How a French speaker writes [n], with hyphens.
String french(int n) {
  const small = [
    'zéro', 'un', 'deux', 'trois', 'quatre', 'cinq', 'six', 'sept', //
    'huit', 'neuf', 'dix', 'onze', 'douze', 'treize', 'quatorze', 'quinze',
    'seize', 'dix-sept', 'dix-huit', 'dix-neuf',
  ];
  const tens = {2: 'vingt', 3: 'trente', 4: 'quarante', 5: 'cinquante'};
  if (n < 20) return small[n];
  if (n < 60) {
    final ten = tens[n ~/ 10]!;
    return switch (n % 10) {
      0 => ten,
      1 => '$ten et un',
      final unit => '$ten-${small[unit]}',
    };
  }
  if (n < 80) {
    return switch (n) {
      60 => 'soixante',
      61 => 'soixante et un',
      71 => 'soixante et onze',
      _ => 'soixante-${small[n - 60]}',
    };
  }
  if (n < 100) {
    return n == 80 ? 'quatre-vingts' : 'quatre-vingt-${small[n - 80]}';
  }
  if (n < 1000) {
    final hundreds = n < 200 ? 'cent' : '${small[n ~/ 100]} cent';
    return n % 100 == 0 ? hundreds : '$hundreds ${french(n % 100)}';
  }
  final thousands = n < 2000 ? 'mille' : '${french(n ~/ 1000)} mille';
  return n % 1000 == 0 ? thousands : '$thousands ${french(n % 1000)}';
}

void main() {
  group('French numbers', () {
    test('the ones that are easy to get wrong', () {
      expect(number('quinze'), 15);
      expect(number('soixante et onze'), 71);
      expect(number('soixante-quinze'), 75);
      expect(number('quatre-vingts'), 80);
      expect(number('quatre vingt onze'), 91);
      expect(number('quatre-vingt-quinze'), 95);
      expect(number('cent vingt'), 120);
      expect(number('mille cinq cents'), 1500);
      expect(number('120'), 120);
    });

    test('every number up to 2 100 reads back as itself', () {
      for (var n = 0; n <= 2100; n++) {
        expect(number(french(n)), n, reason: french(n));
      }
    });

    test('two numbers in a row are not one number', () {
      expect(number('quinze vingt'), isNull);
      expect(number('un deux'), isNull);
      expect(number('vingt dix'), isNull);
    });
  });

  group('a full command', () {
    test('the example of the scope', () {
      expect(
        heard('code vingt-cinq prix quinze dinars quantité trois'),
        product(25, 15000, 3),
      );
      expect(
        heard('Code 25, prix 15 dinars, quantité 3.'),
        product(25, 15000, 3),
      );
    });

    test('price and quantity in any order', () {
      expect(
        heard('code quarante-deux quantité six prix soixante-quinze dinars'),
        product(42, 75000, 6),
      );
    });

    test('a value left out stays null', () {
      expect(heard('code cent dix quantité quinze'), product(110, null, 15));
      expect(
        heard('code trente-trois prix vingt-huit dinars'),
        product(33, 28000),
      );
      expect(heard('code sept'), product(7));
    });

    test('millimes after "dinars", 100 to 999 only', () {
      expect(
        heard('code trois prix quinze dinars cinq cents'),
        product(3, 15500),
      );
      expect(heard('code 3 prix 15 dinars 500'), product(3, 15500));
      expect(
        heard('code seize prix vingt-deux dinars sept cent cinquante'),
        product(16, 22750),
      );
      for (final unclear in [
        'code trois prix quinze dinars cinquante',
        'code trois prix quinze dinars et demi',
        'code trois prix quinze dinars mille',
      ]) {
        expect(parseVoiceCommand(unclear), isA<VoiceUnclear>());
      }
    });

    test('normal words around the values do not matter', () {
      expect(
        heard(
          'alors mes amis le code euh vingt-cinq une robe très jolie le prix '
          "c'est quinze dinars seulement et la quantité de trois et moi",
        ),
        product(25, 15000, 3),
      );
    });

    test('an article after a number is not part of it', () {
      expect(heard('code vingt une robe'), product(20));
      expect(heard('code vingt et une'), product(21));
    });

    test('a code said with its zeros', () {
      expect(heard('code zéro vingt-cinq'), product(25));
      expect(heard('code numéro zéro zéro sept'), product(7));
    });
  });

  group('an unclear value cancels everything', () {
    for (final text in [
      // A price without "dinars" may be millimes.
      'code vingt-cinq prix quinze quantité trois',
      'code vingt-cinq prix dinars quantité trois',
      'code vingt-cinq prix très bas',
      'code vingt-cinq quantité beaucoup',
      'code vingt-cinq quantité zéro',
      'code vingt-cinq prix zéro dinars',
      'code zéro prix quinze dinars',
      // A number without its field name.
      'code vingt-cinq quinze dinars quantité trois',
      'code vingt cinq quinze',
      'code un deux prix quinze dinars',
      'code vingt-cinq non trente prix quinze dinars',
      // Said twice.
      'code vingt-cinq prix quinze dinars prix vingt dinars',
      'code vingt-cinq code trente prix quinze dinars',
      'code 15,5 prix quinze dinars',
      // "vingt-sept" or "vingt, cette robe"?
      'code trois quantité vingt cette robe',
      // 101, or 100 and "une robe"?
      'code cent une robe',
      'code vingt un pantalon',
    ]) {
      test(text, () {
        expect(parseVoiceCommand(text), isA<VoiceUnclear>());
      });
    }
  });

  group('normal speech is not a command', () {
    for (final text in [
      '',
      'prix quinze dinars quantité trois',
      'bonjour tout le monde vingt-cinq personnes',
      'le code promo est dans la description',
      'le code cette semaine',
      'le client suivant arrive',
      'suivant merci',
      'annuler',
    ]) {
      test('"$text"', () {
        expect(parseVoiceCommand(text), isA<VoiceNothing>());
      });
    }
  });

  test('suivant counts only when said alone', () {
    expect(heard('suivant'), const VoiceCommand.next());
    expect(heard('euh suivant'), const VoiceCommand.next());
  });

  test('annuler counts only while a card is showing', () {
    expect(
      heard('non annuler', cardShowing: true),
      const VoiceCommand.cancel(),
    );
    expect(heard('annulé', cardShowing: true), const VoiceCommand.cancel());
    expect(heard('non', cardShowing: true), isNull);
    // Another command still works while a card is showing.
    expect(heard('suivant', cardShowing: true), const VoiceCommand.next());
  });

  test('look-alikes are corrected inside a command only', () {
    expect(
      heard('code vin cinq pris quinze dinars quantité cette'),
      product(25, 15000, 7),
    );
    // Not extended into the value: "trois" cannot be followed by "sept".
    expect(heard('code cinq quantité trois cette robe'), product(5, null, 3));
    // A code that is only a look-alike needs a field name after it.
    expect(heard('code cette prix quinze dinars'), product(7, 15000));
    expect(heard('code cette robe'), isNull);
  });
}
