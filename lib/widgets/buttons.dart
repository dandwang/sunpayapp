import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

import '../common/widgets/custom_safe_area.dart';
import '../i18n/strings.g.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import 'images.dart';
import 'text.dart';
import '/modules/theme/providers.dart';

class ActionButton extends StatelessWidget {
  final EdgeInsets? margin;
  final EdgeInsets? padding;
  final VoidCallback? onPressed;
  final bool useSafeArea;
  final String text;

  const ActionButton({
    super.key,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 16),
    this.padding,
    this.onPressed,
    this.useSafeArea = false,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final child = FilledButton(onPressed: onPressed, child: Text(text));

    return Container(
      // height: 44,
      margin: margin,
      padding: padding,
      child: useSafeArea ? CustomSafeArea(top: false, left: false, right: false, child: child) : child,
    );
  }
}

// class VerificationCodeButton extends ConsumerWidget {
//   final Future<bool> Function() preCountdownHandler;
//   const VerificationCodeButton({super.key, required this.preCountdownHandler});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(
//     countdownProvider,
//   )) {
//     final remainingDuration? => Padding(
//       padding: const EdgeInsets.only(right: 16),
//       child: Text('${remainingDuration.inRoundedSeconds}s'),
//     ),
//     null => Padding(
//       padding: const EdgeInsets.only(right: 4),
//       child: TextButton(
//         onPressed: () async {
//           final shouldStartCountdown = await preCountdownHandler.call();
//           if (shouldStartCountdown) {
//             ref
//                 .read(countdownProvider.notifier)
//                 .start(const Duration(seconds: 60));
//           }
//         },
//         child: Text(t.sms.send),
//       ),
//     ),
//   };
// }

class ColumnButton extends StatelessWidget {
  final Widget? icon;
  final String? iconString;
  final Widget? label;
  final String? labelString;
  final double spacing;
  final EdgeInsets? padding;
  final AlignmentGeometry? alignment;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? overlayColor;
  final BorderSide? borderSide;
  final OutlinedBorder? shape;

  const ColumnButton({
    super.key,
    this.icon,
    this.iconString,
    this.label,
    this.labelString,
    this.spacing = 0,
    this.padding,
    this.alignment,
    this.onPressed,
    this.backgroundColor,
    this.overlayColor = Colors.transparent,
    this.borderSide,
    this.shape,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: alignment != null ? MainAxisSize.min : MainAxisSize.max,
      children: [
        icon ?? UriImage(iconString),
        SizedBox(height: spacing),
        label ??
            Text(
              labelString!,
              style: makeTextStyle(
                size: AppFontSize.medium,
                weight: AppFontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
      ],
    );
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: backgroundColor,
        overlayColor: overlayColor,
        padding: padding,
        side: borderSide,
        shape: shape,
      ),
      child:
          alignment != null
              ? Align(alignment: alignment!, child: content)
              : content,
    );
  }
}

class RowButton extends StatelessWidget {
  final Widget? icon;
  final String? iconString;
  final Widget? label;
  final String? labelString;
  final double spacing;
  final EdgeInsets? padding;
  final AlignmentGeometry? alignment;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? overlayColor;
  final BorderSide? borderSide;
  final OutlinedBorder? shape;

  const RowButton({
    super.key,
    this.icon,
    this.iconString,
    this.label,
    this.labelString,
    this.spacing = 0,
    this.padding,
    this.alignment,
    this.onPressed,
    this.backgroundColor,
    this.overlayColor = Colors.transparent,
    this.borderSide,
    this.shape,
  });

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: alignment != null ? MainAxisSize.min : MainAxisSize.max,
      children: [
        icon ?? UriImage(iconString),
        SizedBox(width: spacing),
        label ??
            Text(
              labelString!,
              style: makeTextStyle(
                size: AppFontSize.medium,
                weight: AppFontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
      ],
    );
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: backgroundColor,
        overlayColor: overlayColor,
        padding: padding,
        side: borderSide,
        shape: shape,
      ),
      child:
          alignment != null
              ? Align(alignment: alignment!, child: content)
              : content,
    );
  }
}

class CopyToClipboardButton extends ConsumerWidget {
  final String text;
  final Color? color;
  final EdgeInsets? padding;

  const CopyToClipboardButton(
    this.text, {
    super.key,
    this.color,
    this.padding = const EdgeInsets.all(4),
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        Clipboard.setData(ClipboardData(text: text));
        showToast(t.system.copiedToClipboard);
      },
      child: Container(
        padding: padding,
        child: SvgPicture.asset(
          'assets/copy_to_clipboard.svg',
          colorFilter:
              color != null ? ColorFilter.mode(color!, BlendMode.srcIn) : null,
        ),
      ),
    );
  }
}

enum ButtonState { enabled, disabled, loading }

class StateButton extends ConsumerWidget {
  const StateButton({
    super.key,
    this.height = 44,
    this.margin = const EdgeInsets.symmetric(horizontal: 15),
    required this.label,
    required this.state,
    this.onPressed,
  });
  final double height;
  final EdgeInsets? margin;
  final String label;
  final ButtonState state;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primaryColor = ref.read(appThemeProvider).colorScheme.primary;
    final textStyle = Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(color: Colors.white);
    final backgroundColor = switch (state) {
      ButtonState.enabled => primaryColor,
      _ => AppColors.greyC5,
    };

    final fontSize = textStyle?.fontSize ?? 16.0;
    final textScaler = MediaQuery.of(context).textScaler;
    final scale = sqrt(textScaler.scale(fontSize) / fontSize);

    Widget child = switch (state) {
      ButtonState.loading => const Center(
        child: CupertinoActivityIndicator(radius: 8),
      ),
      _ => Center(child: Text(label, style: textStyle)),
    };

    Widget contentView = Container(
      width: double.infinity,
      margin: margin,
      height: height * scale,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: child,
    );
    return switch (state) {
      ButtonState.enabled => CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: () {
          if (state == ButtonState.enabled) {
            onPressed?.call();
          }
        },
        child: contentView,
      ),
      _ => contentView,
    };
  }
}
