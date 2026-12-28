import 'dart:async';

import 'package:flutter/widgets.dart';

/// Checks every field of [form]. When one is wrong, brings the first of them
/// on screen, so its message is seen from the save button of a long form.
bool checkForm(GlobalKey<FormState> form) {
  final wrong = form.currentState!.validateGranularly();
  if (wrong.isEmpty) return true;
  unawaited(
    Scrollable.ensureVisible(
      wrong.first.context,
      alignment: 0.2,
      duration: const Duration(milliseconds: 200),
    ),
  );
  return false;
}
