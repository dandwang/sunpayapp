import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/models/apis.dart';
import 'package:sunpay/providers/me.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/cupertino_keyboard.dart';

mixin _Providers {
  BoolValueProvider get isSecondInputProvider => boolValueProvider(BoolValueFamilies.setPinCodeFirst);
  InputProvider get firstInputProvider => inputProvider(InputFamilies.setPinCodeFirst);
  InputProvider get secondInputProvider => inputProvider(InputFamilies.setPinCodeAgain);
  StringValueProvider get errorProvider => stringValueProvider(StringValueFamilies.setPincodeError);
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueFamilies.setPinCodeLoading);
}

enum PinCodeTwiceMode {
  signup,
  other
}

/// 两次PIN码输入
Future<T?> showEnterPinCodeTwice<T>(BuildContext context, {
  required PinCodeTwiceMode mode,
  Map? options,
}) async {
  final route = CupertinoPageRoute<T>(builder: (_) {
    return _EnterPinCodeTwicePage<T>(options: options, mode: mode,);
  });
  return Navigator.of(context).push<T>(route);
}

/// 设置PIN码
class _EnterPinCodeTwicePage<T> extends ConsumerWidget with _Providers {
  const _EnterPinCodeTwicePage({
    super.key,
    this.options,
    required this.mode,
  });
  final PinCodeTwiceMode mode;
  final Map? options;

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
                const SizedBox(height: 30,),
                _TitleText(), 
                const SizedBox(height: 30,),
                const _Inputs(),
                const Spacer(),
                _ErrorText(),
                const SizedBox(height: 10,),
                _SubmitButton<T>(options: options, mode: mode,),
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
              ? t.pinCodeTwice.confirmTitle
              : t.pinCodeTwice.title, 
            style: const TextStyle(fontSize: 28, color: AppColors.text,),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 67),
          child: Text(
            t.pinCodeTwice.hintText,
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

class _SubmitButton<T> extends ConsumerWidget with _Providers {
  const _SubmitButton({ this.options, required this.mode });
  final Map? options;
  final PinCodeTwiceMode mode;

  onSubmit(WidgetRef ref) async {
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
    switch (mode) {
      case PinCodeTwiceMode.signup:
        try {
          ref.read(loadingProvider.notifier).set(true);
          final data = {
            'pinCode': secondInput,
            ...?options
          };
          final params = SignupParams.from(data);
          await ref.read(meProvider.notifier).signup(params);
        } catch (e) {
          showToast('$e');
          ref.read(loadingProvider.notifier).set(false);
        }
        break;
      default:
        Navigator.of(ref.context).pop(secondInput);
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