import 'package:flutter/material.dart';

import '../utils/colors.dart';
import '../widgets/text.dart';

extension RxTextStyle on TextStyle {
  TextStyle size(double fontSize) {
    return copyWith(fontSize: fontSize);
  }

  TextStyle small() {
    return copyWith(fontSize: AppFontSize.small.fontSize);
  }

  TextStyle medium() {
    return copyWith(fontSize: AppFontSize.medium.fontSize);
  }

  TextStyle mediumLarge() {
    return copyWith(fontSize: AppFontSize.mediumLarge.fontSize);
  }

  TextStyle large() {
    return copyWith(fontSize: AppFontSize.large.fontSize);
  }

  TextStyle w500() {
    return copyWith(fontWeight: FontWeight.w500);
  }

  /// w600
  TextStyle semiBold() {
    return copyWith(fontWeight: FontWeight.w600);
  }

  /// w700
  TextStyle bold() {
    return copyWith(fontWeight: FontWeight.bold);
  }

  TextStyle colored(Color color) {
    return copyWith(color: color);
  }

  TextStyle grey8F() {
    return copyWith(color: AppColors.grey8F);
  }

  TextStyle black() {
    return copyWith(color: AppColors.text);
  }
}

double? estimateFontHeight(BuildContext context, double fontSize) {
  const fontSize = 22.0;
  final textScaler = MediaQuery.of(context).textScaler;
  final fontScale = textScaler.scale(fontSize);
  return switch (fontScale) {
    > fontSize => 0.5,
    _ => null,
  };
}