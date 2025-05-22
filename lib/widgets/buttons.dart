import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../common/providers/countdown.dart';
import '../common/extensions/duration.dart';

class BottomFloatingButton extends ConsumerWidget {
  final EdgeInsets margin;
  final VoidCallback? onPressed;
  final Widget child;

  const BottomFloatingButton({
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
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(countdownProvider)) {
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
}
