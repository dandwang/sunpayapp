import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/extensions/sign_mixin.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/providers/apis.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/views.dart';

mixin _Providers {
  InputProvider get passwordProvider => inputProvider(InputFamilies.password);
  InputProvider get confirmPasswordProvider => inputProvider(InputFamilies.confirmPassword);
  BoolValueProvider get visibleProvider => boolValueProvider(BoolValueFamilies.setPasswordVisible);
  BoolValueProvider get confirmVisibleProvider => boolValueProvider(BoolValueFamilies.confirmPasswordVisible); 
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueFamilies.setPasswordLoading);
}

/// 设置用户名与密码
/// 
/// options: 'mobileArea', 'mobileNo', 'payPassword'
/// 
/// [options] 为空时, 调用更新密码接口 '/user/center/updateLoginPassword'
///           不为空时, 调用充值密码接口 '/password/forgetPassword'
Future<bool?> showPasswordSetting(BuildContext context, [Map? options]) async {
  final page = _SetPasswordPage(options: options,);
  final route = MaterialPageRoute<bool>(builder: (_) => page,);
  return await Navigator.of(context).push(route);
}

class _SetPasswordPage extends StatelessWidget {
  const _SetPasswordPage({ this.options });
  final Map? options;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
      ),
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
            const SizedBox(height: 40,),
            _TitleText(),
            const SizedBox(height: 20,),
            _PasswordInput(),
            const SizedBox(height: 20,),
            _ConfirmPasswordInput(),
            const SizedBox(height: 40,),
            _SubmitButton(options: options,),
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
        const SizedBox(height: 10,),
        Text(
          t.setPassword.hintText, 
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.grey8F
          ),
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
    ref.listen(passwordProvider, (_, __) {});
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
    ref.listen(confirmPasswordProvider, (_, __) {});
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
  const _SubmitButton({ this.options });
  final Map? options;

  onSubmit(WidgetRef ref) async {
    final pwd = ref.read(passwordProvider);
    final confirmPwd = ref.read(confirmPasswordProvider);
    if (pwd != confirmPwd) {
      showToast(t.setPassword.notEqual);
      return;
    }
    try {
      ref.read(loadingProvider.notifier).set(true);
      if (options != null) {
        final data = { ...?options, 'loginPassword': pwd, };
        await ref.read(apiResetPasswordProvider(data).future);
      } else {
        await ref.read(apiSetPasswordProvider(pwd).future);
      }
      showToast(t.setPassword.succeed);
      Navigator.of(ref.context).pop(true);
    } catch (e) {
      showToast('$e');
      ref.read(loadingProvider.notifier).set(false);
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
      _ => disabled ? ButtonState.disabled : ButtonState.enabled
    };
    return StateButton(
      label: t.common.done, 
      state: state,
      onPressed: () => onSubmit(ref),
    );
  }
}