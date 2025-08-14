import 'dart:math' show max;

import 'package:flutter/material.dart';

class BottomPadding extends StatelessWidget {
  const BottomPadding({super.key});

  @override
  Widget build(BuildContext context) {
    /// 添加一个最小高度, 不然在Android上靠近屏幕最底部
    final minHeight = max(MediaQuery.of(context).viewPadding.bottom, 16.0);
    return SizedBox(height: minHeight);
  }
}
