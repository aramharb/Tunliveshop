/// The 24 governorates of Tunisia, used for delivery addresses and delivery
/// fees (scope 2.2, 3.1, 3.9). The label is the usual Latin spelling.
enum Governorate {
  tunis('Tunis'),
  ariana('Ariana'),
  benArous('Ben Arous'),
  manouba('Manouba'),
  nabeul('Nabeul'),
  zaghouan('Zaghouan'),
  bizerte('Bizerte'),
  beja('Béja'),
  jendouba('Jendouba'),
  kef('Le Kef'),
  siliana('Siliana'),
  sousse('Sousse'),
  monastir('Monastir'),
  mahdia('Mahdia'),
  sfax('Sfax'),
  kairouan('Kairouan'),
  kasserine('Kasserine'),
  sidiBouzid('Sidi Bouzid'),
  gabes('Gabès'),
  medenine('Médenine'),
  tataouine('Tataouine'),
  gafsa('Gafsa'),
  tozeur('Tozeur'),
  kebili('Kébili');

  const Governorate(this.label);

  /// Shown to users as is (place names are not translated).
  final String label;
}

/// Turns what a user typed into `+216XXXXXXXX`, or null when it is not a
/// Tunisian number. Accepts spaces, dashes, `+216`, `00216` or 8 bare digits.
/// Tunisian numbers have 8 digits; mobiles start with 2, 4, 5 or 9 and fixed
/// lines with 3 or 7.
String? normalizeTunisianPhone(String input) {
  var digits = input.replaceAll(RegExp(r'[\s\-().]'), '');
  if (digits.startsWith('+216')) {
    digits = digits.substring(4);
  } else if (digits.startsWith('00216')) {
    digits = digits.substring(5);
  } else if (digits.length == 11 && digits.startsWith('216')) {
    digits = digits.substring(3);
  }
  if (!RegExp(r'^[234579]\d{7}$').hasMatch(digits)) return null;
  return '+216$digits';
}

/// `+216 22 123 456` for display.
String formatTunisianPhone(String normalized) {
  final d = normalized.replaceFirst('+216', '');
  if (d.length != 8) return normalized;
  return '+216 ${d.substring(0, 2)} ${d.substring(2, 5)} ${d.substring(5)}';
}

/// Usernames: 3 to 20 characters, lowercase letters, digits, `_` and `.`.
bool isValidUsername(String value) =>
    RegExp(r'^[a-z0-9_.]{3,20}$').hasMatch(value);
