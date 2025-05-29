
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/cupertino_keyboard.dart';

mixin _Providers {
  BoolValueProvider get isSecondInputProvider => boolValueProvider(BoolValueFamilies.setPinCodeFirst);
  InputProvider get firstInputProvider => inputProvider(InputFamilies.setPinCodeFirst);
  InputProvider get secondInputProvider => inputProvider(InputFamilies.setPinCodeAgain);
  StringValueProvider get errorProvider => stringValueProvider(StringValueFamilies.setPincodeError);
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueFamilies.setPinCodeLoading);
}

/// 设置PIN码
class PinCodeSettingPage extends StatelessWidget {
  const PinCodeSettingPage({
    super.key,
    this.options
  });
  final Map? options;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: Column(
              children: [
                const SizedBox(height: 30,),
                _TitleText(), 
                const SizedBox(height: 30,),
                const _Inputs(),
                const Spacer(),
                _ErrorText(),
                const SizedBox(height: 10,),
                _SubmitButton(),
                const SizedBox(height: 60,)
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
            isSecondTime 
              ? t.pinCodeSetting.confirmTitle
              : t.pinCodeSetting.title, 
            style: const TextStyle(fontSize: 28, color: AppColors.text,),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 67),
          child: Text(
            t.pinCodeSetting.hintText,
            style: const TextStyle(fontSize: 14, color: AppColors.grey8F,),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _Inputs extends ConsumerWidget with _Providers {
  const _Inputs();

  onSubmit(WidgetRef ref) async {}

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(firstInputProvider, (_, __) {});
    ref.listen(secondInputProvider, (_, __) {});

    final isSecondTimes = ref.watch(isSecondInputProvider);
    final provider = isSecondTimes 
      ? secondInputProvider
      : firstInputProvider;
    final text = ref.watch(provider);
    final error = ref.watch(errorProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Row(
        spacing: 10,
        children: List.generate(6, (index) {
          return Expanded(
            child: _InputTile(
              char: text.isEmpty 
                ? null
                : (index < text.length ? '*' : null),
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
  onSubmit(WidgetRef ref) async {
    final isSecondTimes = ref.read(isSecondInputProvider);
    if (!isSecondTimes) {
      ref.read(isSecondInputProvider.notifier).toggle();
      return;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSecondTimes = ref.watch(isSecondInputProvider);
    final provider = isSecondTimes 
      ? secondInputProvider
      : firstInputProvider;
    final text = ref.watch(provider);
    final loading = ref.watch(loadingProvider);
    
    final state = switch (loading) {
      true => ButtonState.loading,
      _ => text.length == 6
        ? ButtonState.enabled 
        : ButtonState.disabled,
    };

    return StateButton(
      label: t.common.next, 
      state: state,
      margin: const EdgeInsets.symmetric(horizontal: 67),
      onPressed: () => onSubmit(ref),
    );
  }
}

class _Keyboard extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSecondTime = ref.watch(isSecondInputProvider);
    final provider = isSecondTime 
      ? secondInputProvider
      : firstInputProvider;
    return CupertinoNumberKeyboard(
      onInput: (char) {
        final text = ref.read(provider);
        if (text.length == 6) {
          return;
        }
        ref.read(provider.notifier).set(text + char);
      }, 
      onBackspace: () {
        final text = ref.read(provider);
        if (text.isEmpty) {
          return;
        }
        ref.read(provider.notifier).set(text.substring(0, text.length - 1));
      }
    );
  }
}

class _InputTile extends StatelessWidget {
  const _InputTile({ 
    this.char, 
    this.hasFocus = false,
    this.error = false
  });
  final String? char;
  final bool hasFocus;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: hasFocus ? AppColors.primary.withValues(alpha: 0.1) : AppColors.greyF6,
          borderRadius: BorderRadius.circular(6),
          border: error
            ? Border.all(color: const Color(0xFFD70000))
            : (hasFocus ? Border.all(color: AppColors.primary) : null),
        ),
        child: char != null
          ? Center(child: Text(char!, style: const TextStyle(fontSize: 22),),)
          : null,
      ),
    );
  }
}