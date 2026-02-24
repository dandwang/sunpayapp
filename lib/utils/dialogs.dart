import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lanton/utils/constants.dart';
import 'package:lanton/utils/routes.dart';

import '../i18n/strings.g.dart';
import '../pages/kyc.dart';
import '../providers/app_env.dart';
import '../widgets/dialogs.dart';
import '../widgets/text.dart';
import '../widgets/tiles.dart';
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

/// 切换环境弹窗（仅非生产包应暴露入口；生产包调用前需判断 [isEnvProd] 并 return）。
void showEnvironmentDialog(BuildContext context) {
  final container = ProviderScope.containerOf(context);
  showDialog<void>(
    barrierDismissible: false,
    context: context,
    builder: (ctx) => UncontrolledProviderScope(
      container: container,
      child: const _EnvironmentDialogContent(),
    ),
  );
}

class _EnvironmentDialogContent extends ConsumerWidget {
  const _EnvironmentDialogContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentEnv = ref.watch(currentEnvProvider);
    final talkerEnabled = ref.watch(talkerEnabledProvider);
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 24),
          const Text('切换环境'),
          IconButton(
            icon: Image.asset(
              'assets/close_circle.png',
              color: AppColors.text2,
            ),
            onPressed: () => Navigator.of(context).pop(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            ...AppEnv.values.map((env) {
              final selected = currentEnv == env.name;
              return ListTile(
                title: AppText(
                  env.name.toUpperCase(),
                  size: AppFontSize.medium,
                  weight: AppFontWeight.semiBold,
                ),
                trailing: selected
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  ref.read(currentEnvProvider.notifier).set(env.name);
                  Navigator.of(context).pop();
                },
              );
            }),
            const AppDivider(),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('调试日志 (Talker)'),
                Switch(
                  value: talkerEnabled,
                  onChanged: (value) {
                    ref.read(talkerEnabledProvider.notifier).set(value);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showFreezeDialog(BuildContext context) async {
  final confirmed = await showAppDialog(
    context: context,
    titleText: t.common.tips,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/alert.png'),
        const SizedBox(height: 16),
        Text(
          t.finance.asset.freezeDesc,
          style: const TextStyle(fontWeight: FontWeight.w600),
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
