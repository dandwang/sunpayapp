import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sunpay/utils/constants.dart';

import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/me.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/dialogs.dart';
import '../utils/overlays.dart';
import '../widgets/buttons.dart';
import '../widgets/inputs.dart';
import '../widgets/text.dart';
import '../widgets/wrappers.dart';

class SetPasswordPage extends ConsumerWidget {
  final _showPlainPasswordNotifier = ValueNotifier(false);
  final _showPlainConfirmedPasswordNotifier = ValueNotifier(false);

  SetPasswordPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final password = ref.watch(_passwordProvider);
    final confirmedPassword = ref.watch(_confirmedPasswordProvider);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            const SizedBox(height: 62),
            AppText(
              t.password.change,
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
            const SizedBox(height: 12),
            AppText(t.password.newHint, size: AppFontSize.mediumLarge),
            const SizedBox(height: 36),
            AppText(t.password.anew, size: AppFontSize.mediumLarge),
            const SizedBox(height: 8),
            BoxWrapper(
              backgroundColor: AppColors.backgroundInput,
              child: ValueListenableBuilder(
                valueListenable: _showPlainPasswordNotifier,
                builder: (_, showPlainPassword, _) {
                  return Row(
                    children: [
                      Expanded(
                        child: InputText(
                          inputProvider: _passwordProvider,
                          isDense: _isDense,
                          obscureText: !showPlainPassword,
                          suffixIconConstraints: _suffixIconConstraints,
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          _showPlainPasswordNotifier.value = !showPlainPassword;
                        },
                        icon: SvgPicture.asset(
                          showPlainPassword
                              ? '$assetPath/eye_opened.svg'
                              : '$assetPath/eye_closed.svg',
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            AppText(t.password.confirm, size: AppFontSize.mediumLarge),
            const SizedBox(height: 8),
            BoxWrapper(
              backgroundColor: AppColors.backgroundInput,
              child: ValueListenableBuilder(
                valueListenable: _showPlainConfirmedPasswordNotifier,
                builder: (_, showPlainPassword, _) {
                  return Row(
                    children: [
                      Expanded(
                        child: InputText(
                          inputProvider: _confirmedPasswordProvider,
                          isDense: _isDense,
                          obscureText: !showPlainPassword,
                          suffixIconConstraints: _suffixIconConstraints,
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          _showPlainConfirmedPasswordNotifier.value =
                              !showPlainPassword;
                        },
                        icon: SvgPicture.asset(
                          showPlainPassword
                              ? '$assetPath/eye_opened.svg'
                              : '$assetPath/eye_closed.svg',
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 48),
            ActionButton(
              text: t.common.next,
              onPressed: () async {
                bool ok = await _setPassword(ref, password, confirmedPassword);
                if (!ok) return;
                final confirmed = await showAppDialog(
                  dissmissible: false,
                  closable: false,
                  isFilledButton: false,
                  titleText: t.common.tips,
                  contentText: t.password.changeSucceeded,
                );
                if (confirmed ?? false) {
                  ref.read(meProvider.notifier).logout();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  bool get _isDense => true;
  BoxConstraints get _suffixIconConstraints =>
      const BoxConstraints.tightFor(width: 32);

  Future<bool> _setPassword(
    WidgetRef ref,
    String password,
    String confirmedPassword,
  ) async {
    try {
      if (password != confirmedPassword) {
        showToast(t.error.password.mismatch);
        return false;
      }
      if (password.length < 8) {
        showToast(t.error.password.length);
        return false;
      }
      showLoading();
      await ref.read(apiSetPasswordProvider(password).future);
      return true;
    } catch (e) {
      showErrorToast(e);
      return false;
    } finally {
      hideLoading();
    }
  }

  InputProvider get _passwordProvider => inputProvider(InputClan.password);
  InputProvider get _confirmedPasswordProvider =>
      inputProvider(InputClan.confirmPassword);
}
