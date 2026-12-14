/// Formats integer millimes as dinars, for example `45500` -> `45.500 DT`.
String formatMillimes(int millimes) {
  final dinars = millimes ~/ 1000;
  final rest = (millimes % 1000).toString().padLeft(3, '0');
  return '$dinars.$rest DT';
}
