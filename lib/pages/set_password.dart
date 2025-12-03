import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../extensions/sign_mixin.dart';
import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/inputs.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../widgets/views.dart';

mixin _Providers {
  TextInputProvider get passwordProvider =>
      textInputProvider(TextInputClan.password);
  TextInputProvider get confirmPasswordProvider =>
      textInputProvider(TextInputClan.confirmPassword);
  BoolValueProvider get visibleProvider =>
      boolValueProvider(BoolValueClan.setPasswordVisible);
  BoolValueProvider get confirmVisibleProvider =>
      boolValueProvider(BoolValueClan.confirmPasswordVisible);
  BoolValueProvider get loadingProvider =>
      boolValueProvider(BoolValueClan.setPasswordLoading);
}

/// 设置用户名与密码
///
/// options: 'mobileArea', 'mobileNo', 'payPassword'
///
/// [options] 为空时, 调用更新密码接口 '/user/center/updateLoginPassword'
///           不为空时, 调用充值密码接口 '/password/forgetPassword'
Future<bool?> showPasswordSetting(BuildContext context, [Map? options]) async {
  return context.pushNamed(AppRoute.setPassword2.name, extra: options);
}

class SetPassword2Page extends StatelessWidget {
  const SetPassword2Page({super.key, this.options});
  final Map? options;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white),
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            _TitleText(),
            const SizedBox(height: 20),
            _PasswordInput(),
            const SizedBox(height: 20),
            _ConfirmPasswordInput(),
            const SizedBox(height: 40),
            _SubmitButton(options: options),
          ],
        ),
      ),
    );
  }
}

class _TitleText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Widget child = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TitleTile(t.setPassword.title),
        const SizedBox(height: 10),
        Text(
          t.setPassword.hintText,
          style: const TextStyle(fontSize: 14, color: AppColors.grey8F),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: child,
    );
  }
}

class _PasswordInput extends ConsumerWidget with _Providers, SignMixin {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(passwordProvider, (_, _) {});
    final visible = ref.watch(visibleProvider);

    return TextInputView(
      title: t.setPassword.password,
      placeholder: t.setPassword.pPassword,
      obscureText: !visible,
      trailing: buildVisibleButton(
        visible: visible,
        onPressed: () {
          ref.watch(visibleProvider.notifier).set(!visible);
        },
      ),
      onChanged: (text) {
        ref.read(passwordProvider.notifier).set(text);
      },
    );
  }
}

class _ConfirmPasswordInput extends ConsumerWidget with _Providers, SignMixin {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(confirmPasswordProvider, (_, _) {});
    final visible = ref.watch(confirmVisibleProvider);

    return TextInputView(
      title: t.setPassword.confirmPassword,
      placeholder: t.setPassword.pConfirmPassword,
      obscureText: !visible,
      trailing: buildVisibleButton(
        visible: visible,
        onPressed: () {
          ref.watch(confirmVisibleProvider.notifier).set(!visible);
        },
      ),
      onChanged: (text) {
        ref.read(confirmPasswordProvider.notifier).set(text);
      },
    );
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {
  const _SubmitButton({this.options});
  final Map? options;

  void onSubmit(WidgetRef ref) async {
    final pwd = ref.read(passwordProvider);
    final confirmPwd = ref.read(confirmPasswordProvider);
    if (pwd != confirmPwd) {
      showToast(t.setPassword.notEqual);
      return;
    }
    try {
      ref.read(loadingProvider.notifier).set(true);
      if (options != null) {
        final data = {...?options, 'loginPassword': pwd};
        await ref.read(apiResetPasswordProvider(data).future);
      } else {
        await ref.read(apiSetPasswordProvider(pwd).future);
      }
      if (!ref.context.mounted) return;
      showToast(t.setPassword.succeed);
      Navigator.of(ref.context).pop(true);
    } catch (e) {
      if (ref.context.mounted) {
        showErrorToast(e);
        ref.read(loadingProvider.notifier).set(false);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pwd = ref.watch(passwordProvider);
    final confirmPwd = ref.watch(confirmPasswordProvider);
    final loading = ref.watch(loadingProvider);
    final disabled = pwd.isEmpty || confirmPwd.isEmpty;
    final state = switch (loading) {
      true => ButtonState.loading,
      _ => disabled ? ButtonState.disabled : ButtonState.enabled,
    };
    return StateButton(
      label: t.common.done,
      state: state,
      onPressed: () => onSubmit(ref),
    );
  }
}
