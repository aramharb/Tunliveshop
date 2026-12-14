import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/text/arabizi.dart';

void main() {
  test('number letters match their spelled forms', () {
    expect(normalizeArabizi('a7mar'), normalizeArabizi('ahmar'));
    expect(normalizeArabizi('9ahwa'), normalizeArabizi('kahwa'));
    expect(normalizeArabizi('3ers'), normalizeArabizi('aers'));
  });

  test('sh/ch, kh/5 and accents are unified', () {
    expect(normalizeArabizi('shkoun'), normalizeArabizi('chkoun'));
    expect(normalizeArabizi('khobz'), normalizeArabizi('5obz'));
    expect(normalizeArabizi('Crème'), normalizeArabizi('creme'));
  });

  test('repeated letters and spaces collapse', () {
    expect(normalizeArabizi('bechhhi'), 'bechi');
    expect(normalizeArabizi('  Robe   A7MAR '), 'robe ahmar');
  });
}
