import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/utils/colors.dart';

import '../common/providers/countdown.dart';
import '../common/extensions/duration.dart';

class ActionButton extends ConsumerWidget {
  final EdgeInsets margin;
  final VoidCallback? onPressed;
  final Widget child;

  const ActionButton({
    super.key,
    this.margin = EdgeInsets.zero,
    this.onPressed,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      height: 54,
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          foregroundColor: Colors.white,
          textStyle: Theme.of(
            context,
          ).textTheme.labelLarge!.copyWith(fontSize: 18),
        ),
        child: child,
      ),
    );
  }
}

class VerificationCodeButton extends ConsumerWidget {
  final Future<bool> Function() preCountdownHandler;
  const VerificationCodeButton({super.key, required this.preCountdownHandler});

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(
    countdownProvider,
  )) {
    final remainingDuration? => Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Text('${remainingDuration.inRoundedSeconds}s'),
    ),
    null => Padding(
      padding: const EdgeInsets.only(right: 4),
      child: TextButton(
        onPressed: () async {
          final shouldStartCountdown = await preCountdownHandler.call();
          if (shouldStartCountdown) {
            ref
                .read(countdownProvider.notifier)
                .start(const Duration(seconds: 60));
          }
        },
        child: const Text('获取验证码'),
      ),
    ),
  };
}

class ColumnButton extends ConsumerWidget {
  final String icon;
  final String text;
  final double spacing;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final BorderSide? borderSide;
  final OutlinedBorder? shape;

  const ColumnButton({
    super.key,
    required this.icon,
    required this.text,
    this.spacing = 6,
    this.onPressed,
    this.backgroundColor,
    this.borderSide,
    this.shape,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      backgroundColor: backgroundColor,
      side: borderSide,
      shape: shape,
    ),
    child: Column(
      children: [
        Image.asset(icon),
        SizedBox(height: spacing),
        Text(
          text,
          style: Theme.of(context).textTheme.labelMedium!,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

enum ButtonState {
  enabled,
  disabled,
  loading
}

class StateButton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
      color: Colors.white
    );
    final backgroundColor = switch (state) {
      ButtonState.enabled => AppColors.primary,
      _ => AppColors.greyC5
    };

    Widget child = switch (state) {
      ButtonState.loading => Center(
        child: CupertinoActivityIndicator(radius: 8,),
      ),
      _ => Center(
        child: Text(label, style: textStyle,),
      ),
    };

    Widget contentView = Container(
      width: double.infinity,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6)
      ),
      child: child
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
      _ => contentView
    };
  }
}