import 'dart:math';

import 'package:flutter/material.dart';

extension ContextExtension on BuildContext {
  double get bottomPadding => max(MediaQuery.of(this).viewPadding.bottom, 16.0);
}
