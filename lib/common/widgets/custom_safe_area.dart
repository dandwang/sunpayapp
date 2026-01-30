import 'package:flutter/material.dart';

class CustomSafeArea extends SafeArea {
  const CustomSafeArea({
    super.key, 
    super.left = true,
    super.top = true,
    super.right = true,
    super.bottom = true,
    super.minimum = const .symmetric(horizontal: 15, vertical: 16),
    super.maintainBottomViewPadding = false,
    required super.child,
  });

  const CustomSafeArea.all({
    super.key,
    bool isSafe = true,
    EdgeInsets minimum = const .symmetric(horizontal: 15, vertical: 16),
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