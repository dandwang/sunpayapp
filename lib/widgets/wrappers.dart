import 'package:flutter/material.dart';

class BoxWrapper extends StatelessWidget {
  final EdgeInsets? margin;
  final EdgeInsets? padding;
  final Color? backgroundColor;
  final Color borderColor;
  final double? borderRadius;
  final Widget child;

  const BoxWrapper({
    super.key,
    this.margin,
    this.padding,
    this.backgroundColor = Colors.white,
    this.borderColor = Colors.white,
    this.borderRadius = 6,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: margin,
    padding: padding,
    decoration: BoxDecoration(
      color: backgroundColor,
      border: Border.all(color: borderColor, width: 0.5),
      borderRadius:
          borderRadius != null ? BorderRadius.circular(borderRadius!) : null,
    ),
    child: child,
  );
}
