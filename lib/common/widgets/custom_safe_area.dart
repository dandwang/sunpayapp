import 'package:flutter/material.dart';

class CustomSafeArea extends SafeArea {
  CustomSafeArea({
    super.key,
    super.left = true,
    super.top = true,
    super.right = true,
    super.bottom = true,
    EdgeInsets minimum = const EdgeInsets.fromLTRB(15, 16, 15, 48),
    super.maintainBottomViewPadding = false,
    required super.child,
  }): super(
    minimum: minimum.copyWith(
      left: left ? null : 0,
      top: top ? null : 0,
      right: right ? null : 0,
      bottom: bottom ? null : 0,
    ),
  );

  const CustomSafeArea.all({
    super.key,
    bool isSafe = true,
    EdgeInsets minimum = const .fromLTRB(15, 16, 15, 48),
    super.maintainBottomViewPadding = false,
    required super.child,
  }): super(
    left: isSafe,
    top: isSafe,
    right: isSafe,
    bottom: isSafe,
    minimum: isSafe ? minimum : .zero,
  );
}