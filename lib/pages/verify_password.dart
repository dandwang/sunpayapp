import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/inputs.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../utils/sheets.dart';
import '../widgets/buttons.dart';
import '../widgets/inputs.dart';
import '../widgets/sheets.dart';
import '../widgets/text.dart';
import '../widgets/wrappers.dart';
import 'set_pin_code.dart';

enum VerifyPasswordReason {
  changePassword,
  changePinCode;

  String get title => switch (this) {
    VerifyPasswordReason.changePassword => t.password.change,
    VerifyPasswordReason.changePinCode => t.pin.change,
  };

  TextInputProvider get passwordProvider => switch (this) {
    VerifyPasswordReason.changePassword => textInputProvider(
      TextInputClan.changePassword,
    ),
    VerifyPasswordReason.changePinCode => textInputProvider(
      TextInputClan.changePinCode,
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
            AppText(
              t.password.verify,
              fontSize: 28,
              weight: AppFontWeight.medium,
            ),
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
            AppText(t.password.current, size: AppFontSize.mediumLarge),
            const SizedBox(height: 8),
            BoxWrapper(
              backgroundColor: AppColors.backgroundInput,
              child: ValueListenableBuilder(
                valueListenable: _showPlainPasswordNotifier,
                builder: (_, showPlainPassword, _) {
                  return Row(
                    children: [
                      Expanded(
                        child: AppTextInput(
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
                child: AppText(t.password.forget, color: AppColors.blue),
                onPressed: () {
                  showAppSheet(context, builder: (_) => const ContactUsSheet());
                },
              ),
            ),
            const SizedBox(height: 48),
            ActionButton(
              text: t.common.next,
              onPressed: () async {
                final passed = await _checkPassword(ref, password);
                if (!passed) return;
                if (!context.mounted) return;
                switch (widget.reason) {
                  case VerifyPasswordReason.changePassword:
                    context.pushNamed(AppRoute.setPassword.name);
                  case VerifyPasswordReason.changePinCode:
                    final succeeded = await showPinCodeSetting(context);
                    if (!context.mounted) return;
                    if (succeeded ?? false) {
                      showToast(t.common.xxxSucceeded(xxx: t.pin.change));
                      context.goNamed(AppRoute.home.name);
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
