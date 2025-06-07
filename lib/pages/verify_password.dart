import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/providers/apis.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/wrappers.dart';

import '../common/utils/text.dart';
import '../utils/colors.dart';
import '../utils/routes.dart';
import '../widgets/input.dart';
import 'set_pin_code.dart';

enum VerifyPasswordReason {
  changePassword,
  changePinCode;

  String get title => switch (this) {
    VerifyPasswordReason.changePassword => '修改密码',
    VerifyPasswordReason.changePinCode => '修改PIN码',
  };

  InputProvider get passwordProvider => switch (this) {
    VerifyPasswordReason.changePassword => inputProvider(
      InputClan.changePassword,
    ),
    VerifyPasswordReason.changePinCode => inputProvider(
      InputClan.changePinCode,
    ),
  };
}

class VerifyPasswordPage extends ConsumerStatefulWidget {
  final VerifyPasswordReason reason;

  const VerifyPasswordPage({super.key, required this.reason});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _VerifyPasswordPageState();
}

class _VerifyPasswordPageState extends ConsumerState<VerifyPasswordPage> {
  final _showPlainPasswordNotifier = ValueNotifier(false);

  @override
  Widget build(BuildContext context) {
    final password = ref.watch(widget.reason.passwordProvider);
    return Scaffold(
      appBar: AppBar(title: Text(widget.reason.title)),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            const SizedBox(height: 62),
            makeText('验证登录密码', fontSize: 28, weight: AppFontWeight.medium),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 22,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 36),
            makeText('当前密码', size: AppFontSize.mediumLarge),
            const SizedBox(height: 8),
            BoxWrapper(
              backgroundColor: AppColors.backgroundInput,
              child: ValueListenableBuilder(
                valueListenable: _showPlainPasswordNotifier,
                builder: (_, showPlainPassword, _) {
                  return Row(
                    children: [
                      Expanded(
                        child: InputWidget(
                          inputProvider: widget.reason.passwordProvider,
                          isDense: true,
                          obscureText: !showPlainPassword,
                          suffixIconConstraints: const BoxConstraints.tightFor(
                            width: 32,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          _showPlainPasswordNotifier.value = !showPlainPassword;
                        },
                        icon: SvgPicture.asset(
                          showPlainPassword
                              ? 'assets/eye_opened.svg'
                              : 'assets/eye_closed.svg',
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                child: makeText('忘记密码?', color: AppColors.blue),
                onPressed: () {},
              ),
            ),
            const SizedBox(height: 48),
            ActionButton(
              text: '下一步',
              onPressed: () async {
                final passed = await _checkPassword(ref, password);
                if (!passed) return;
                switch (widget.reason) {
                  case VerifyPasswordReason.changePassword:
                    context.pushNamed(AppRoute.setPassword.name);
                  case VerifyPasswordReason.changePinCode:
                    final succeeded = await showPinCodeSetting(context);
                    if (succeeded ?? false) {
                      showToast('修改PIN码成功');
                      ref.context.goNamed(AppRoute.home.name);
                    }
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _checkPassword(WidgetRef ref, String password) async {
    try {
      showLoading();
      await ref.read(apiCheckPasswordProvider(password: password).future);
      return true;
    } catch (e) {
      showErrorToast(e);
      return false;
    } finally {
      hideLoading();
    }
  }
}
