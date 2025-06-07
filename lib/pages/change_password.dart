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
import '../providers/me.dart';
import '../utils/colors.dart';
import '../utils/dialogs.dart';
import '../utils/routes.dart';
import '../widgets/input.dart';

class ChangePasswordPage extends ConsumerWidget {
  final bool isNewPasswordPage;
  final _showPlainPasswordNotifier = ValueNotifier(false);
  final _showPlainConfirmedPasswordNotifier = ValueNotifier(false);

  ChangePasswordPage({super.key, required this.isNewPasswordPage});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    final oldPassword = ref.watch(_oldPasswordProvider);
    final newPassword = ref.watch(_newPasswordProvider);
    final confirmedPassword = ref.watch(_confirmedPasswordProvider);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            const SizedBox(height: 62),
            makeText('修改密码', fontSize: 28, weight: AppFontWeight.medium),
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
            if (isNewPasswordPage) ...[
              const SizedBox(height: 12),
              makeText('请设置新的登录密码，长度必须大于等于8位', size: AppFontSize.mediumLarge),
            ],
            const SizedBox(height: 36),
            makeText(
              isNewPasswordPage ? '新的登录密码' : '当前登录密码',
              size: AppFontSize.mediumLarge,
            ),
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
                          inputProvider:
                              isNewPasswordPage
                                  ? _newPasswordProvider
                                  : _oldPasswordProvider,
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
            if (isNewPasswordPage) ...[
              const SizedBox(height: 24),
              makeText('再次确认密码', size: AppFontSize.mediumLarge),
              const SizedBox(height: 8),
              BoxWrapper(
                backgroundColor: AppColors.backgroundInput,
                child: ValueListenableBuilder(
                  valueListenable: _showPlainConfirmedPasswordNotifier,
                  builder: (_, showPlainPassword, _) {
                    return Row(
                      children: [
                        Expanded(
                          child: InputWidget(
                            inputProvider: _confirmedPasswordProvider,
                            isDense: true,
                            obscureText: !showPlainPassword,
                            suffixIconConstraints:
                                const BoxConstraints.tightFor(width: 32),
                          ),
                        ),
                        IconButton(
                          onPressed: () async {
                            _showPlainConfirmedPasswordNotifier.value =
                                !showPlainPassword;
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
              const SizedBox(height: 24),
            ] else ...[
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  child: makeText('忘记密码?', color: AppColors.blue),
                  onPressed: () {},
                ),
              ),
            ],
            const SizedBox(height: 48),
            ActionButton(
              text: '下一步',
              onPressed: () async {
                if (isNewPasswordPage) {
                  bool ok = await _setNewPassword(
                    ref,
                    newPassword,
                    confirmedPassword,
                  );
                  if (!ok) return;
                  final confirmed = await showAppDialog(
                    dissmissible: false,
                    closable: false,
                    isFilledButton: false,
                    titleText: '提示',
                    contentText: '您已成功修改登录密码，需要请使用新的密码重新登录',
                  );
                  if (confirmed ?? false) {
                    ref.read(meProvider.notifier).logout();
                  }
                } else {
                  final passed = await _checkOldPassword(ref, oldPassword);
                  if (passed) {
                    // go to set new password
                    context.pushNamed(
                      AppRoute.changePassword.name,
                      queryParameters: {
                        AppRouteQueryParameter.isNew.name: 'true',
                      },
                    );
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _checkOldPassword(WidgetRef ref, String password) async {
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

  Future<bool> _setNewPassword(
    WidgetRef ref,
    String password,
    String confirmedPassword,
  ) async {
    try {
      if (password != confirmedPassword) {
        showToast('两次输入的密码不一致');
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

  InputProvider get _oldPasswordProvider =>
      inputProvider(InputClan.oldPassword);
  InputProvider get _newPasswordProvider => inputProvider(InputClan.password);
  InputProvider get _confirmedPasswordProvider =>
      inputProvider(InputClan.confirmPassword);
}
