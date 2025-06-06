import 'package:flutter/material.dart';
import 'package:sunpay/common/utils/text.dart';
import 'package:sunpay/utils/colors.dart';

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