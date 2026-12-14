/// Normalises Tunisian Arabizi and French spellings so search matches the
/// usual variants: `a7mar` finds `ahmar`, `9ahwa` finds `kahwa`, `chkoun`
/// finds `shkoun`, `bechhhi` finds `bechi`.
///
/// The same rules exist in SQL (`public.normalize_arabizi`) so the server and
/// the fake backend agree.
String normalizeArabizi(String input) {
  var s = input.toLowerCase().trim();
  const accents = {
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'à': 'a', 'â': 'a', //
    'î': 'i', 'ï': 'i', 'ô': 'o', 'ù': 'u', 'û': 'u', 'ç': 'c',
  };
  accents.forEach((from, to) => s = s.replaceAll(from, to));
  s = s
      .replaceAll('sh', 'ch')
      .replaceAll('kh', '5')
      .replaceAll('gh', '8')
      .replaceAll('7', 'h')
      .replaceAll('3', 'a')
      .replaceAll('9', 'k')
      .replaceAll('q', 'k')
      .replaceAll('2', 'a');
  // Collapse repeated letters ("bechhhi" -> "bechi") and extra spaces.
  s = s.replaceAllMapped(RegExp(r'(.)\1+'), (m) => m[1]!);
  return s.replaceAll(RegExp(r'\s+'), ' ');
}
