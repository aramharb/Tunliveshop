/// One word of recognised speech, lower case and without accents.
///
/// [word] is the word the parser reads. When the recogniser wrote a word that
/// only sounds like a number or a field name, [word] is the corrected one and
/// [guessed] is true: such a word counts only inside a command.
typedef SpokenWord = ({String raw, String word, bool guessed});

/// Words that sound like a number or a field name in French (ADR 0019).
///
/// This table must be fixed before the counted test of P4-10. It has not been
/// tuned on any recording yet.
const Map<String, String> lookAlikes = {
  'vin': 'vingt',
  'vins': 'vingt',
  'vain': 'vingt',
  'cette': 'sept',
  'cet': 'sept',
  'set': 'sept',
  'sans': 'cent',
  'sang': 'cent',
  'saint': 'cinq',
  'sein': 'cinq',
  'sain': 'cinq',
  'sis': 'six',
  'si': 'six',
  'dis': 'dix',
  'dit': 'dix',
  'pris': 'prix',
  'prit': 'prix',
  'prie': 'prix',
  'dinard': 'dinar',
};

/// Other spellings of the same word: these are not guesses.
const Map<String, String> _spellings = {
  'vingts': 'vingt',
  'cents': 'cent',
  'une': 'un',
  'codes': 'code',
  'quantites': 'quantite',
  'dinars': 'dinar',
  'suivants': 'suivant',
};

const Map<String, int> _units = {
  'un': 1, 'deux': 2, 'trois': 3, 'quatre': 4, 'cinq': 5, //
  'six': 6, 'sept': 7, 'huit': 8, 'neuf': 9,
};

const Map<String, int> _teens = {
  'dix': 10, 'onze': 11, 'douze': 12, 'treize': 13, //
  'quatorze': 14, 'quinze': 15, 'seize': 16,
};

const Map<String, int> _tens = {
  'vingt': 20, 'trente': 30, 'quarante': 40, 'cinquante': 50, //
};

const Map<String, String> _accents = {
  'à': 'a', 'â': 'a', 'ä': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'î': 'i', 'ï': 'i', 'ô': 'o', 'ö': 'o', 'ù': 'u', 'û': 'u', 'ü': 'u',
  'ç': 'c', 'œ': 'oe',
};

/// Splits recognised text into words. Hyphens and apostrophes separate words,
/// so "quatre-vingt-dix" reads the same with or without them.
List<SpokenWord> splitSpeech(String text) {
  var s = text.toLowerCase();
  _accents.forEach((from, to) => s = s.replaceAll(from, to));
  s = s
      .replaceAll(RegExp("[-'’#]"), ' ')
      // Sentence marks go; "15,5" keeps its comma and stays unreadable.
      .replaceAll(RegExp(r'[.,;:!?]+(?=\s|$)'), ' ')
      .trim();
  if (s.isEmpty) return const [];
  return [
    for (final raw in s.split(RegExp(r'\s+')))
      (
        raw: raw,
        word: _spellings[raw] ?? lookAlikes[raw] ?? raw,
        guessed: lookAlikes.containsKey(raw),
      ),
  ];
}

/// Whether [w] is really a number word or digits, not a look-alike.
bool isNumberWord(SpokenWord w) =>
    !w.guessed &&
    (w.word == 'zero' ||
        w.word == 'cent' ||
        w.word == 'mille' ||
        w.word == 'soixante' ||
        _units.containsKey(w.word) ||
        _teens.containsKey(w.word) ||
        _tens.containsKey(w.word) ||
        RegExp(r'^\d').hasMatch(w.word));

/// A number read from [splitSpeech] words: its value and the index just
/// after its last word.
typedef SpokenNumber = ({int value, int end});

/// Reads the longest French number (0 to 999 999) starting at [start], or
/// null when there is none. Look-alikes are read as numbers here: the caller
/// decides whether a guess is safe.
SpokenNumber? readNumber(List<SpokenWord> words, int start) {
  final first = _at(words, start);
  if (first == null) return null;
  if (RegExp(r'^\d{1,6}$').hasMatch(first)) {
    return (value: int.parse(first), end: start + 1);
  }
  if (first == 'zero') return (value: 0, end: start + 1);

  final head = _below1000(words, start);
  final milleAt = head?.end ?? start;
  final canMultiply = head == null || head.value > 1;
  if (_at(words, milleAt) == 'mille' && canMultiply) {
    final thousands = (head?.value ?? 1) * 1000;
    final rest = _below1000(words, milleAt + 1);
    return (
      value: thousands + (rest?.value ?? 0),
      end: rest?.end ?? milleAt + 1,
    );
  }
  return head;
}

String? _at(List<SpokenWord> words, int i) =>
    i < words.length ? words[i].word : null;

SpokenNumber? _below1000(List<SpokenWord> words, int i) {
  final unit = _units[_at(words, i)];
  final hundredAt = unit != null && unit > 1 ? i + 1 : i;
  if (_at(words, hundredAt) == 'cent') {
    final hundreds = (hundredAt == i ? 1 : unit!) * 100;
    final rest = _below100(words, hundredAt + 1);
    return (
      value: hundreds + (rest?.value ?? 0),
      end: rest?.end ?? hundredAt + 1,
    );
  }
  return _below100(words, i);
}

SpokenNumber? _below100(List<SpokenWord> words, int i) {
  final word = _at(words, i);
  // 80 to 99.
  if (word == 'quatre' && _at(words, i + 1) == 'vingt') {
    final rest = _below20(words, i + 2);
    return (value: 80 + (rest?.value ?? 0), end: rest?.end ?? i + 2);
  }
  // 60 to 79: "soixante et onze", "soixante quinze".
  if (word == 'soixante') {
    if (_at(words, i + 1) == 'et') {
      final next = _at(words, i + 2);
      if (next == 'un') return (value: 61, end: i + 3);
      if (next == 'onze') return (value: 71, end: i + 3);
    }
    final rest = _at(words, i + 1) == 'un' ? null : _below20(words, i + 1);
    return (value: 60 + (rest?.value ?? 0), end: rest?.end ?? i + 1);
  }
  final ten = _tens[word];
  if (ten != null) {
    if (_at(words, i + 1) == 'et' && _at(words, i + 2) == 'un') {
      return (value: ten + 1, end: i + 3);
    }
    // "vingt un" is not French for 21: "vingt, une robe" is more likely.
    final unit = _units[_at(words, i + 1)];
    return unit == null || unit == 1
        ? (value: ten, end: i + 1)
        : (value: ten + unit, end: i + 2);
  }
  return _below20(words, i);
}

SpokenNumber? _below20(List<SpokenWord> words, int i) {
  final word = _at(words, i);
  final teen = _teens[word];
  if (teen != null) {
    final unit = _units[_at(words, i + 1)];
    if (teen == 10 && unit != null && unit >= 7) {
      return (value: 10 + unit, end: i + 2);
    }
    return (value: teen, end: i + 1);
  }
  final unit = _units[word];
  return unit == null ? null : (value: unit, end: i + 1);
}
