import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lanton/utils/routes.dart';

import '../i18n/strings.g.dart';
import '../pages/kyc.dart';
import '../widgets/dialogs.dart';
import '../widgets/text.dart';
import 'colors.dart';
import 'globals.dart';

/// Return true on confirmed, false or null on cancelled
Future<bool?> showAppDialog({
  BuildContext? context,
  String? titleText,
  String? contentText,
  Widget? content,
  String? confirmButtonText,
  bool dissmissible = true,
  bool closable = true,
  bool isFilledButton = true,
  VoidCallback? onConfirm,
}) async {
  return showDialog<bool>(
    context: context ?? rootNavigatorKey.currentContext!,
    barrierDismissible: dissmissible,
    builder: (BuildContext context) {
      onPressed() {
        if (onConfirm != null) {
          onConfirm.call();
        } else {
          Navigator.of(context).pop(true);
        }
      }

      return AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        alignment: const Alignment(0, -0.3),
        titlePadding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        title: DialogTitle(title: titleText ?? '', closable: closable),
        content:
            content ??
            switch (contentText) {
              final contentText? => Text(
                contentText,
                style: makeTextStyle(
                  color: AppColors.text2,
                  size: AppFontSize.medium,
                ),
                textAlign: TextAlign.center,
              ),
              null => null,
            },
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              isFilledButton
                  ? FilledButton(
                      onPressed: onPressed,
                      child: Text(confirmButtonText ?? t.common.ok),
                    )
                  : TextButton(
                      onPressed: onPressed,
                      child: AppText(
                        confirmButtonText ?? t.common.ok,
                        color: AppColors.primary,
                      ),
                    ),
            ],
          ),
        ],
      );
    },
  );
}

Future<void> showGoKycDialog(BuildContext context) async {
  final confirmed = await showAppDialog(
    context: context,
    titleText: t.common.tips,
    contentText: t.kyc.tipsRequired,
    confirmButtonText: t.kyc.go,
  );
  if (!context.mounted) return;
  if (confirmed ?? false) {
    showKycAuth(context);
  }
}

Future<void> showRiskDialog(BuildContext context) async {
  final confirmed = await showAppDialog(
    context: context,
    titleText: t.common.tips,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/alert.png'),
        const SizedBox(height: 16),
        const Text(
          'ss该资产存在安全风险如有疑问请联系客服资产存在安全风险如有疑问请联系客服',
          style: TextStyle(fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
      ],
    ),
    confirmButtonText: t.customerService.chat,
  );
  if (!context.mounted) return;
  if (confirmed ?? false) {
    context.pushNamed(AppRoute.customerService.name);
  }
}
