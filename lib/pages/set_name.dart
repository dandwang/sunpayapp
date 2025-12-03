import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../extensions/sign_mixin.dart';
import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/inputs.dart';
import '../providers/values.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../widgets/views.dart';

mixin _Providers {
  TextInputProvider get nameProvider => textInputProvider(TextInputClan.name);
  StringValueProvider get nameErrorProvider =>
      stringValueProvider(StringValueClan.nameError);
  TextInputProvider get passwordProvider =>
      textInputProvider(TextInputClan.password);
  StringValueProvider get passwordErrorProvider =>
      stringValueProvider(StringValueClan.passwordError);
  BoolValueProvider get visibleProvider =>
      boolValueProvider(BoolValueClan.setNamePasswordVisible);
  BoolValueProvider get loadingProvider =>
      boolValueProvider(BoolValueClan.setNameLoading);
}

/// 设置用户名与密码
Future<bool?> showNameSetting(
  BuildContext context, {
  required String token,
}) async {
  return context.pushNamed<bool>(
    AppRoute.setName.name,
    queryParameters: {AppRouteQueryParameter.token.name: token},
  );
}

class SetNamePage extends StatelessWidget {
  const SetNamePage({super.key, required this.token});
  final String token;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white),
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
              _SubmitButton(token: token),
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
    ref.listen(nameProvider, (_, _) {});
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
    ref.listen(passwordProvider, (_, _) {});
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
        },
      ),
      onChanged: (text) {
        ref.read(passwordErrorProvider.notifier).set('');
        ref.read(passwordProvider.notifier).set(text);
      },
    );
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {
  const _SubmitButton({required this.token});
  final String token;

  void onSubmit(WidgetRef ref) async {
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
      await ref.read(
        apiSetNameAndPasswordProvider(
          userName: name,
          password: password,
          token: token,
        ).future,
      );
      if (!ref.context.mounted) return;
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
    final loading = ref.watch(loadingProvider);
    final name = ref.watch(nameProvider);
    final password = ref.watch(passwordProvider);
    final disabled = name.isEmpty || password.isEmpty;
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
