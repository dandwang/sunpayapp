import 'package:flutter/material.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class BoxWrapper extends StatelessWidget {
  final Widget? label;
  final double? width;
  final double? height;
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
    this.width,
    this.height,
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
    const defaultFontSize = 14.0;
    final scaledFontSize = MediaQuery.of(context).textScaler.scale(defaultFontSize);
    final delta = scaledFontSize - defaultFontSize;
    final verticalPadding = (delta / 2).clamp(0.0, double.infinity);
    final content = Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding ?? EdgeInsets.symmetric(vertical: verticalPadding),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor, width: borderWidth),
        borderRadius: borderRadius != null
            ? BorderRadius.circular(borderRadius!)
            : null,
      ),
      child: child,
    );
    return label != null
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              content,
              Positioned(
                left: 20 + (margin?.left ?? 0),
                top: -scaledFontSize / 1.5 + (margin?.top ?? 0),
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

  const KeyboardVisibilityWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) => KeyboardVisibilityBuilder(
    builder: (context, keyboardVisible) =>
        Visibility(visible: !keyboardVisible, child: child),
  );
}
