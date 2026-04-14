import 'package:flutter/material.dart';

class AppColors {
  /// 延迟设置主要颜色
  static late Color primary;
  static Color get lightPrimary => Color.lerp(primary, Colors.white, 0.9)!;
  static const text = Colors.black;
  static const text2 = Color(0xFF797979);
  static const text3 = Color(0xFF302F2F);
  static const hintText = Color(0xFFC5C5C5);
  static const background = Color(0xFFF8F8F8);
  static const background2 = Color(0xFFF0F0F0);
  static const background3 = Color(0xFFF3F3F3);
  static const backgroundInputReadOnly = Color(0xFFD5D5D5);
  static const backgroundInput = Color(0xFFE5E5E5);
  static const dashline = Color(0xFFEEEEEE);
  static const divider = Color(0xFFDEDEDE);
  static const grey21 = Color(0xFF212121);
  static const grey77 = Color(0xFF777777);
  static const grey8F = Color(0xFF8F8F8F);
  static const grey99 = Color(0xFF999999);
  static const greyA3 = Color(0xFFA3A3A3);
  static const greyBB = Color(0xFFBBBBBB);
  static const greyEE = Color(0xFFEEEEEE);
  static const greyC5 = Color(0xFFC5C5C5);
  static const greyD5 = Color(0xFFD5D5D5);
  static const greyF5 = Color(0xFFF5F5F5);
  static const greyF6 = Color(0xFFF5F6F8);
  static const greyF8 = Color(0xFFF8F8F8);
  static const orange = Color(0xFFF37337);
  static const orangeF6 = Color(0xFFFDFAF6);
  static const orange60 = Color(0xFFFF6600);
  static const orange98 = Color(0xFFDB983B);
  static const orange28 = Color(0xFFFF8D28);
  static const red = Color(0xFFE21A1A);
  static const error = Color(0xFFB00020);
  static const blue = Color(0xFF005EFF);
  static const green = Color(0xFF2BA588);
  static const buttonBackground = Color(0xFFF5F7FA);
}
