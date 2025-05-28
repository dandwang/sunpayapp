import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/views.dart';

mixin _Providers {
  InputProvider get passwordProvider => inputProvider(InputFamilies.password);
  InputProvider get confirmPasswordProvider => inputProvider(InputFamilies.confirmPassword);
  BoolValueProvider get visibleProvider => boolValueProvider(BoolValueFamilies.setPasswordVisible);
  BoolValueProvider get confirmVisibleProvider => boolValueProvider(BoolValueFamilies.confirmPasswordVisible); 
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueFamilies.setPasswordLoading);
}

class SetPasswordPage extends StatelessWidget {
  const SetPasswordPage({
    super.key,
    this.options
  });
  final Map? options;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      resizeToAvoidBottomInset: false,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40,),
          _TitleText(),
          const SizedBox(height: 20,),
          _PasswordInput(),
          const SizedBox(height: 20,),
          _ConfirmPasswordInput(),
          const SizedBox(height: 40,),
          _SubmitButton(),
        ],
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

class _PasswordInput extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(passwordProvider, (_, __) {});
    final visible = ref.watch(visibleProvider);

    return TextInputView(
      title: t.setPassword.password,
      placeholder: t.setPassword.pPassword, 
      obscureText: !visible,
      trailing: IconButton(
        onPressed: () {
          ref.watch(visibleProvider.notifier).set(!visible);
        }, 
        icon: Icon(
          visible ? Icons.visibility : Icons.visibility_off, 
          size: 18,
        ),
      ),
      onChanged: (text) {
        ref.read(passwordProvider.notifier).set(text);
      },
    );
  }
}

class _ConfirmPasswordInput extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(confirmPasswordProvider, (_, __) {});
    final visible = ref.watch(confirmVisibleProvider);

    return TextInputView(
      title: t.setPassword.confirmPassword,
      placeholder: t.setPassword.pConfirmPassword,
      obscureText: !visible, 
      trailing: IconButton(
        onPressed: () {
          ref.watch(confirmVisibleProvider.notifier).set(!visible);
        }, 
        icon: Icon(
          visible ? Icons.visibility : Icons.visibility_off, 
          size: 18,
        ),
      ),
      onChanged: (text) {
        ref.read(confirmPasswordProvider.notifier).set(text);
      },
    );
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {

  onSubmit(WidgetRef ref) async {
    ref.context.goNamed(AppRoute.login.name);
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