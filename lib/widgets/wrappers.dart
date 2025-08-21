import 'package:flutter/material.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class BoxWrapper extends StatelessWidget {
  final Widget? label;
  final EdgeInsets? margin;
  final EdgeInsets? padding;
  final Color? backgroundColor;
  final Color borderColor;
  final double? borderRadius;
  final double borderWidth;
  final Widget child;

  const BoxWrapper({
    super.key,
    this.label,
    this.margin,
    this.padding,
    this.backgroundColor = Colors.white,
    this.borderColor = Colors.white,
    this.borderRadius = 6,
    this.borderWidth = 0.5,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor, width: borderWidth),
        borderRadius:
            borderRadius != null ? BorderRadius.circular(borderRadius!) : null,
      ),
      child: child,
    );
    return label != null
        ? Stack(
          clipBehavior: Clip.none,
          children: [
            content,
            Positioned(
              left: 20,
              top: -10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                color: backgroundColor,
                child: label,
              ),
            ),
          ],
        )
        : content;
  }
}

class KeyboardVisibilityWrapper extends StatelessWidget {
  final Widget child;

  const KeyboardVisibilityWrapper({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => KeyboardVisibilityBuilder(
        builder: (context, keyboardVisible) => Visibility(
          visible: !keyboardVisible,
          child: child,
        ),
      );
}
