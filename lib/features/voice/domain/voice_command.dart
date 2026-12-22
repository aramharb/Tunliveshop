import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/voice/domain/french_numbers.dart';

part 'voice_command.freezed.dart';
part 'voice_command.g.dart';

/// What a seller can ask for by voice (scope 18.4).
@Freezed(unionKey: 'type')
sealed class VoiceCommand with _$VoiceCommand {
  /// "code 25, prix 15 dinars, quantité 3". A value that was not said is
  /// null and stays as it is on the product.
  const factory VoiceCommand.product({
    required int code,
    int? priceMillimes,
    int? quantity,
  }) = ProductVoiceCommand;

  /// "suivant", like the "Elli ba3dou" button.
  const factory VoiceCommand.next() = NextVoiceCommand;

  /// "annuler", while a card is showing.
  const factory VoiceCommand.cancel() = CancelVoiceCommand;

  factory VoiceCommand.fromJson(Map<String, dynamic> json) =>
      _$VoiceCommandFromJson(json);
}

/// What one phrase means.
sealed class VoiceParse {
  const VoiceParse();
}

/// Normal speech: nothing to do and nothing to show.
final class VoiceNothing extends VoiceParse {
  const VoiceNothing();
}

/// A command with a value that was said but is not clear: nothing is applied.
final class VoiceUnclear extends VoiceParse {
  const VoiceUnclear();
}

final class VoiceHeard extends VoiceParse {
  const VoiceHeard(this.command);
  final VoiceCommand command;
}

/// Hesitations allowed around "suivant" and between "code" and its number.
const Set<String> _hesitations = {'euh', 'heu', 'hum', 'hein', 'ben'};

/// Small words allowed between "prix" or "quantité" and the number.
const Set<String> _links = {
  ..._hesitations,
  'de', 'du', 'a', 'est', 'c', 'le', 'la', //
};

/// Reads one phrase, with the strict rules of ADR 0019.
///
/// [cardShowing] tells whether the seller is looking at a card he can still
/// cancel: only then does "annuler" count.
VoiceParse parseVoiceCommand(String text, {bool cardShowing = false}) {
  final words = splitSpeech(text);
  if (cardShowing &&
      words.any(
        (w) => const {'annuler', 'annule', 'annulez'}.contains(w.word),
      )) {
    return const VoiceHeard(VoiceCommand.cancel());
  }
  final said = [
    for (final w in words)
      if (!_hesitations.contains(w.word)) w.word,
  ];
  if (said.length == 1 && said.single == 'suivant') {
    return const VoiceHeard(VoiceCommand.next());
  }
  for (var i = 0; i < words.length; i++) {
    if (words[i].word != 'code') continue;
    final code = _readCode(words, i + 1);
    // "code" without a number is normal speech ("code promo").
    if (code != null) return _ProductParser(words).parse(code);
  }
  return const VoiceNothing();
}

/// The number after "code", or null when no command starts here. A number
/// made only of look-alikes ("code cette...") starts a command only when a
/// field name follows it.
_Value? _readCode(List<SpokenWord> words, int start) {
  var i = start;
  while (i < words.length &&
      (_hesitations.contains(words[i].word) || words[i].word == 'numero')) {
    i++;
  }
  final from = i;
  // Products show as #025, so "zéro vingt-cinq" is a normal way to say it.
  while (i + 1 < words.length &&
      words[i].word == 'zero' &&
      isNumberWord(words[i + 1])) {
    i++;
  }
  // Digits that are not a whole number: said, but not readable.
  if (i < words.length &&
      isNumberWord(words[i]) &&
      readNumber(words, i) == null) {
    return const (value: null, end: 0);
  }
  final number = readNumber(words, i);
  if (number == null) return null;
  final sure = words.sublist(from, number.end).any(isNumberWord);
  final next = number.end < words.length ? words[number.end].word : null;
  if (!sure && next != 'prix' && next != 'quantite') return null;
  return _checked(words, number);
}

/// A value that was said: [value] is null when it is not clear.
typedef _Value = ({int? value, int end});

/// Refuses a number whose end cannot be trusted: another number right after
/// it, or a last word that may belong to the next words ("vingt cette robe",
/// "cent une robe").
_Value _checked(List<SpokenWord> words, SpokenNumber number) {
  final end = number.end;
  if (end < words.length) {
    final next = words[end];
    if (isNumberWord(next) && next.raw != 'une') return (value: null, end: end);
    final field = const {'prix', 'quantite', 'dinar'}.contains(next.word);
    final last = words[end - 1];
    final article =
        last.raw == 'une' && end > 1 && isNumberWord(words[end - 2]);
    if ((last.guessed || article) && !field) return (value: null, end: end);
  }
  return (value: number.value, end: end);
}

class _ProductParser {
  _ProductParser(this.words);

  final List<SpokenWord> words;
  int? _price;
  int? _quantity;

  VoiceParse parse(_Value code) {
    final codeValue = code.value;
    if (codeValue == null || codeValue <= 0) return const VoiceUnclear();
    var i = code.end;
    while (i < words.length) {
      final w = words[i];
      final int? next;
      switch (w.word) {
        case 'prix':
          next = _price == null ? _readPrice(i + 1) : null;
        case 'quantite':
          next = _quantity == null ? _readQuantity(i + 1) : null;
        case 'code':
          // A second code: we cannot tell which one is meant.
          next = null;
        default:
          // "une robe" is normal speech; any other number is a value that
          // was said without its field name.
          final stray = isNumberWord(w) && w.word != 'un';
          next = stray ? null : i + 1;
      }
      if (next == null) return const VoiceUnclear();
      i = next;
    }
    return VoiceHeard(
      VoiceCommand.product(
        code: codeValue,
        priceMillimes: _price,
        quantity: _quantity,
      ),
    );
  }

  int _skipLinks(int i) {
    var at = i;
    while (at < words.length && _links.contains(words[at].word)) {
      at++;
    }
    return at;
  }

  /// Reads "N", keeps it, and returns the index after it; null when unclear.
  int? _readQuantity(int start) {
    final number = readNumber(words, _skipLinks(start));
    if (number == null) return null;
    final value = _checked(words, number).value;
    if (value == null || value <= 0) return null;
    _quantity = value;
    return number.end;
  }

  /// Reads "N dinars [N]" the same way. The part after "dinars" is millimes
  /// and must be 100 to 999: "15 dinars 50" is ambiguous.
  int? _readPrice(int start) {
    final dinars = readNumber(words, _skipLinks(start));
    if (dinars == null || _checked(words, dinars).value == null) return null;
    var end = dinars.end;
    if (end >= words.length || words[end].word != 'dinar') return null;
    end++;

    // "quinze dinars et cinq cents", but also "et demi", which we refuse.
    var at = end;
    if (at < words.length && words[at].word == 'et') at++;
    if (at < words.length && const {'demi', 'demie'}.contains(words[at].word)) {
      return null;
    }
    var millimes = 0;
    final rest = readNumber(words, at);
    if (rest != null) {
      final sure = words.sublist(at, rest.end).any(isNumberWord);
      final inRange = rest.value >= 100 && rest.value <= 999;
      if (sure || inRange) {
        if (!inRange || _checked(words, rest).value == null) return null;
        millimes = rest.value;
        end = rest.end;
      }
    }
    final price = dinars.value * 1000 + millimes;
    if (price <= 0) return null;
    _price = price;
    return end;
  }
}
