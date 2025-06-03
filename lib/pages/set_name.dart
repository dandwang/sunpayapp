import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/extensions/sign_mixin.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/models/apis.dart';
import 'package:sunpay/pages/pin_code_twice.dart';
import 'package:sunpay/providers/apis.dart';
import 'package:sunpay/providers/me.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/overlays.dart';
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
    required this.telCode,
    required this.telNo,
    required this.verificationCode
  });
  final String telCode;
  final String telNo;
  final String verificationCode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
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
              _SubmitButton(
                telCode: telCode,
                telNo: telNo,
                verificationCode: verificationCode,
              ),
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
    final loading = ref.watch(loadingProvider);
    return TextInputView(
      title: t.setName.name,
      placeholder: t.setName.pName, 
      readOnly: loading,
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
    final loading = ref.watch(loadingProvider);
    return TextInputView(
      title: t.setName.password,
      placeholder: t.setName.pPassword,
      obscureText: !visible, 
      readOnly: loading,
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
  _SubmitButton({
    required this.telCode,
    required this.telNo,
    required this.verificationCode,
  });
  final String telCode;
  final String telNo;
  final String verificationCode;

  onSubmit(WidgetRef ref) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final name = ref.read(nameProvider);
    final password = ref.read(passwordProvider);
    if (name.length < 2 || name.length > 16) {
      return showToast(t.setName.limitHintText);
    } 
    try {
      ref.read(loadingProvider.notifier).set(true);
      await ref.read(apiUniqueNameProvider(name).future);
      ref.read(loadingProvider.notifier).set(true);
      final data = {
        'mobileArea': telCode,
        'mobileNo': telNo,
        'userName': name,
        'userLoginPassword': password,
        'verifyCode': verificationCode,
      };
      final params = SignupParams.from(data);
      await ref.read(meProvider.notifier).signup(params);
    } catch (e) {
      showToast('$e');
      ref.read(loadingProvider.notifier).set(false);
    }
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