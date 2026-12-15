import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/result.dart';

/// The Edge Functions pass rule errors through only when they know the code,
/// so their list must match the app's [RuleCode].
void main() {
  test('Edge Functions know every RuleCode', () {
    final ts = File('supabase/functions/_shared/http.ts').readAsStringSync();
    final listed = RegExp(
      r'^  "(\w+)",$',
      multiLine: true,
    ).allMatches(ts).map((m) => m.group(1)).toSet();
    expect(listed, RuleCode.values.map((c) => c.name).toSet());
  });
}
