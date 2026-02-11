import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/inputs.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../widgets/cupertino_keyboard.dart';

mixin _Providers {
  BoolValueProvider get isSecondInputProvider =>
      boolValueProvider(BoolValueClan.setPinCodeFirst);
  TextInputProvider get firstInputProvider =>
      textInputProvider(TextInputClan.setPinCodeFirst);
  TextInputProvider get secondInputProvider =>
      textInputProvider(TextInputClan.setPinCodeAgain);
  StringValueProvider get errorProvider =>
      stringValueProvider(StringValueClan.setPincodeError);
  BoolValueProvider get loadingProvider =>
      boolValueProvider(BoolValueClan.setPinCodeLoading);
}

enum PinCodeTwiceMode { signup, other }

/// 设置PIN码
/// if token is not null: sets pin code for the first time
/// if token is null: update pin code
Future<bool?> showPinCodeSetting(
  BuildContext context, {
  String? token,
  String? oldPinCode,
  String? verificationCode,
}) async {
  return context.pushNamed<bool>(
    AppRoute.setPinCode.name,
    queryParameters: {
      if (token != null) AppRouteQueryParameter.token.name: token,
      if (oldPinCode != null) AppRouteQueryParameter.password.name: oldPinCode,
      if (verificationCode != null)
        AppRouteQueryParameter.verificationCode.name: verificationCode,
    },
  );
}

/// 设置PIN码
class SetPinCodePage extends ConsumerWidget with _Providers {
  const SetPinCodePage({
    super.key,
    this.token,
    this.oldPinCode,
    this.verificationCode,
  });
  final String? token;
  final String? oldPinCode;
  final String? verificationCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        leading: BackButton(
          onPressed: () {
            if (ref.read(isSecondInputProvider)) {
              if (ref.read(loadingProvider)) {
                return;
              }
              ref.read(isSecondInputProvider.notifier).set(false);
              return;
            }
            Navigator.of(context).pop();
          },
        ),
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: Column(
              children: [
                const SizedBox(height: 30),
                _TitleText(),
                const SizedBox(height: 30),
                const _Inputs(),
                const Spacer(),
                _ErrorText(),
                const SizedBox(height: 10),
                _SubmitButton(
                  token: token,
                  oldPinCode: oldPinCode,
                  verificationCode: verificationCode,
                ),
                const SizedBox(height: 60),
              ],
            ),
          ),
          _Keyboard(),
        ],
      ),
    );
  }
}

class _TitleText extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSecondTime = ref.watch(isSecondInputProvider);
    return Column(
      spacing: 10,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Text(
            isSecondTime ? t.pinCodeTwice.confirmTitle : t.pinCodeTwice.title,
            style: const TextStyle(fontSize: 28, color: AppColors.text),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 67),
          child: Text(
            t.pinCodeTwice.hintText,
            style: const TextStyle(fontSize: 14, color: AppColors.grey8F),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _Inputs extends ConsumerWidget with _Providers {
  const _Inputs();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(firstInputProvider, (_, _) {});
    ref.listen(secondInputProvider, (_, _) {});

    final isSecondTimes = ref.watch(isSecondInputProvider);
    final provider = isSecondTimes ? secondInputProvider : firstInputProvider;
    final text = ref.watch(provider);
    final error = ref.watch(errorProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Row(
        spacing: 10,
        children: List.generate(6, (index) {
          return Expanded(
            child: _InputTile(
              char: text.isEmpty ? null : (index < text.length ? '*' : null),
              hasFocus: text.length == index,
              error: error.isNotEmpty,
            ),
          );
        }),
      ),
    );
  }
}

class _ErrorText extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(errorProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Text(
        error,
        style: const TextStyle(fontSize: 14, color: Colors.red),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {
  const _SubmitButton({this.token, this.oldPinCode, this.verificationCode});
  final String? token;
  final String? oldPinCode;
  final String? verificationCode;

  void onSubmit(WidgetRef ref) async {
    final isSecondTimes = ref.read(isSecondInputProvider);
    if (!isSecondTimes) {
      ref.read(isSecondInputProvider.notifier).toggle();
      return;
    }
    final firstInput = ref.read(firstInputProvider);
    final secondInput = ref.read(secondInputProvider);
    if (firstInput != secondInput) {
      ref.read(errorProvider.notifier).set(t.pinCodeTwice.notEqual);
      return;
    }
    try {
      ref.read(loadingProvider.notifier).set(true);
      if (token != null) {
        // set pin code
        await ref.read(
          apiSetPinCodeProvider(code: secondInput, token: token!).future,
        );
      } else {
        // update pin code
        await ref.read(
          apiUpdatePinCodeProvider(
            pinCode: secondInput,
            oldPinCode: oldPinCode!,
            verificationCode: verificationCode!,
          ).future,
        );
      }
      if (!ref.context.mounted) return;
      Navigator.of(ref.context).pop(true);
    } catch (e) {
      showErrorToast(e);
      if (ref.context.mounted) {
        _reset(ref);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSecondTimes = ref.watch(isSecondInputProvider);
    final provider = isSecondTimes ? secondInputProvider : firstInputProvider;
    final text = ref.watch(provider);
    final loading = ref.watch(loadingProvider);

    final state = switch (loading) {
      true => ButtonState.loading,
      _ => text.length == 6 ? ButtonState.enabled : ButtonState.disabled,
    };

    return StateButton(
      label: t.common.next,
      state: state,
      margin: const EdgeInsets.symmetric(horizontal: 67),
      onPressed: () => onSubmit(ref),
    );
  }

  void _reset(WidgetRef ref) {
    ref.read(loadingProvider.notifier).set(false);
    ref.read(firstInputProvider.notifier).set('');
    ref.read(secondInputProvider.notifier).set('');
    ref.read(isSecondInputProvider.notifier).set(false);
    ref.read(errorProvider.notifier).set('');
  }
}

class _Keyboard extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSecondTime = ref.watch(isSecondInputProvider);
    final provider = isSecondTime ? secondInputProvider : firstInputProvider;
    return CupertinoNumberKeyboard(
      random: true,
      onInput: (char) {
        final text = ref.read(provider);
        if (text.length == 6) {
          return;
        }
        ref.read(provider.notifier).set(text + char);
      },
      onBackspace: () {
        if (ref.read(loadingProvider)) {
          return;
        }
        if (ref.read(errorProvider).isNotEmpty) {
          ref.invalidate(errorProvider);
          ref.invalidate(secondInputProvider);
          return;
        }
        final text = ref.read(provider);
        if (text.isEmpty) {
          return;
        }
        ref.read(provider.notifier).set(text.substring(0, text.length - 1));
      },
    );
  }
}

class _InputTile extends StatelessWidget {
  const _InputTile({this.char, this.hasFocus = false, this.error = false});
  final String? char;
  final bool hasFocus;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: hasFocus
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.greyF6,
          borderRadius: BorderRadius.circular(6),
          border: error
              ? Border.all(color: const Color(0xFFD70000))
              : (hasFocus ? Border.all(color: AppColors.primary) : null),
        ),
        child: char != null
            ? Center(child: Text(char!, style: const TextStyle(fontSize: 22)))
            : null,
      ),
    );
  }
}
