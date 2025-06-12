import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/extensions/sign_mixin.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/providers/apis.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/views.dart';

mixin _Providers {
  InputProvider get nameProvider => inputProvider(InputClan.name);
  StringValueProvider get nameErrorProvider => stringValueProvider(StringValueClan.nameError);
  InputProvider get passwordProvider => inputProvider(InputClan.password);
  StringValueProvider get passwordErrorProvider => stringValueProvider(StringValueClan.passwordError);
  BoolValueProvider get visibleProvider => boolValueProvider(BoolValueClan.setNamePasswordVisible);
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueClan.setNameLoading);
}

/// 设置用户名与密码
Future<bool?> showNameSetting(BuildContext context, {
  required String token
}) async {
  final page = _SetNamePage(token: token,);
  final route = MaterialPageRoute<bool>(builder: (_) => page,);
  return await Navigator.of(context).push(route);
}

class _SetNamePage extends StatelessWidget {
  const _SetNamePage({ required this.token });
  final String token;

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
              _SubmitButton(token: token,),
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
    final error = ref.watch(nameErrorProvider);
    final loading = ref.watch(loadingProvider);
    return TextInputView(
      title: t.setName.name,
      placeholder: t.setName.pName, 
      readOnly: loading,
      errorText: error.isEmpty ? null : error,
      maxLength: 16,
      onChanged: (text) {
        ref.read(nameErrorProvider.notifier).set('');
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
    final error = ref.watch(passwordErrorProvider);
    return TextInputView(
      title: t.setName.password,
      placeholder: t.setName.pPassword,
      obscureText: !visible, 
      readOnly: loading,
      errorText: error.isEmpty ? null : error,
      trailing: buildVisibleButton(
        visible: visible,
        onPressed: () {
          ref.read(visibleProvider.notifier).set(!visible);
        }
      ),
      onChanged: (text) {
        ref.read(passwordErrorProvider.notifier).set('');
        ref.read(passwordProvider.notifier).set(text);
      },
    );
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {
  const _SubmitButton({ required this.token, });
  final String token;

  onSubmit(WidgetRef ref) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final name = ref.read(nameProvider);
    if (name.length < 2 || name.length > 16) {
      ref.read(nameErrorProvider.notifier).set(t.setName.limitHintText);
      return;
    }
    final password = ref.read(passwordProvider);
    final reg = RegExp(r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{6,}$');
    if (!reg.hasMatch(password)) {
      ref.read(passwordErrorProvider.notifier).set(t.setName.passwordCondition);
      return;
    }
    try {
      ref.read(loadingProvider.notifier).set(true);
      await ref.read(apiUniqueNameProvider(name).future);
      await ref.read(apiSetNameAndPasswordProvider(
        userName: name, 
        password: password,
        token: token
      ).future);
      Navigator.of(ref.context).pop(true);
    } catch (e) {
      showErrorToast(e);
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