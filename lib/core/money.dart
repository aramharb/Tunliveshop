/// Formats integer millimes as dinars, for example `45500` -> `45.500 DT`.
/// A loss shows with a minus sign (`-500` -> `-0.500 DT`).
String formatMillimes(int millimes) {
  final sign = millimes < 0 ? '-' : '';
  final abs = millimes.abs();
  final dinars = abs ~/ 1000;
  final rest = (abs % 1000).toString().padLeft(3, '0');
  return '$sign$dinars.$rest DT';
}

/// The same, shorter for a small card: whole dinars lose their zeros
/// (`45000` -> `45 DT`, `45500` -> `45.500 DT`).
String formatMillimesShort(int millimes) =>
    millimes % 1000 == 0 ? '${millimes ~/ 1000} DT' : formatMillimes(millimes);

/// Reads dinars typed by a user (`7`, `7.5`, `7,500`, `7.500 DT`) as
/// millimes. Null when it is not a number with at most 3 decimals.
int? parseDinars(String input) {
  final text = input
      .trim()
      .toUpperCase()
      .replaceAll('DT', '')
      .replaceAll('TND', '')
      .trim()
      .replaceAll(',', '.');
  final match = RegExp(r'^(\d{1,7})(?:\.(\d{1,3}))?$').firstMatch(text);
  if (match == null) return null;
  final dinars = int.parse(match.group(1)!);
  final decimals = (match.group(2) ?? '').padRight(3, '0');
  return dinars * 1000 + int.parse(decimals);
}

/// `7.500` for an input field (no currency sign, trailing zeros kept short).
String millimesToInput(int millimes) {
  final dinars = millimes ~/ 1000;
  final rest = millimes % 1000;
  if (rest == 0) return '$dinars';
  return '$dinars.${rest.toString().padLeft(3, '0').replaceFirst(RegExp(r'0+$'), '')}';
}
