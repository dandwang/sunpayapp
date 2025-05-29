import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/extensions/sign_mixin.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/views.dart';

mixin _Providers {
  InputProvider get nameProvider => inputProvider(InputFamilies.name);
  InputProvider get passwordProvider => inputProvider(InputFamilies.password);
  BoolValueProvider get visibleProvider => boolValueProvider(BoolValueFamilies.setNamePasswordVisible);
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueFamilies.setNameLoading);
}

class SetNamePage extends StatelessWidget {
  const SetNamePage({ 
    super.key,
    required this.phoneNumber,
    required this.verificationCode
  });
  final String phoneNumber;
  final String verificationCode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: GestureDetector(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: TitleTile(t.setName.title),
              ),
              const SizedBox(height: 30),
              _NameInput(),
              _PasswordInput(),
              const SizedBox(height: 40),
              _SubmitButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _NameInput extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(nameProvider, (_, __) {});
    return TextInputView(
      title: t.setName.name,
      placeholder: t.setName.pName, 
      onChanged: (text) {
        ref.read(nameProvider.notifier).set(text);
      },
    );
  }
}

class _PasswordInput extends ConsumerWidget with _Providers, SignMixin {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(passwordProvider, (_, __) {});
    final visible = ref.watch(visibleProvider);
    return TextInputView(
      title: t.setName.password,
      placeholder: t.setName.pPassword,
      obscureText: !visible, 
      trailing: buildVisibleButton(
        visible: visible,
        onPressed: () {
          ref.read(visibleProvider.notifier).set(!visible);
        }
      ),
      onChanged: (text) {
        ref.read(passwordProvider.notifier).set(text);
      },
    );
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {

  onSubmit(WidgetRef ref) async {
    final name = ref.watch(nameProvider);
    final password = ref.watch(passwordProvider);
    if (name.length < 2 || name.length > 16) {
      return showToast(t.setName.limitHintText);
    } 
    ref.watch(loadingProvider.notifier).set(true);
    await Future.delayed(const Duration(seconds: 3));
    ref.context.goNamed(AppRoute.pinCodeSetting.name);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(loadingProvider);
    final name = ref.watch(nameProvider);
    final password = ref.watch(passwordProvider);
    final disabled = name.isEmpty || password.isEmpty;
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