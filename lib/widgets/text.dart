import 'package:flutter/material.dart';

enum AppFontSize {
  large,
  mediumLarge,
  medium,
  mediumSmall,
  small;

  double get fontSize => switch (this) {
    AppFontSize.large => 16,
    AppFontSize.mediumLarge => 15,
    AppFontSize.medium => 14,
    AppFontSize.mediumSmall => 13,
    AppFontSize.small => 12,
  };
}

enum AppFontWeight {
  bold,
  semiBold,
  medium,
  normal;

  FontWeight get fontWeight => switch (this) {
    AppFontWeight.bold => FontWeight.w700,
    AppFontWeight.semiBold => FontWeight.w600,
    AppFontWeight.medium => FontWeight.w500,
    AppFontWeight.normal => FontWeight.w400,
  };
}

class AppText extends StatelessWidget {
  final String text;
  final Color? color;
  final AppFontSize? size;
  final double? fontSize;
  final AppFontWeight? weight;

  const AppText(
    this.text, {
    super.key,
    this.color,
    this.size,
    this.fontSize,
    this.weight,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: makeTextStyle(
        color: color,
        size: size,
        fontSize: fontSize,
        weight: weight,
      ),
    );
  }
}

TextStyle makeTextStyle({
  Color? color,
  AppFontSize? size,
  double? fontSize,
  AppFontWeight? weight,
}) => TextStyle(
  color: color,
  fontSize: size?.fontSize ?? fontSize,
  fontWeight: weight?.fontWeight,
);
