
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/cupertino_keyboard.dart';

/// 设置PIN码, 和输入PIN不一样
class PinCodeSettingPage extends StatelessWidget {
  const PinCodeSettingPage({
    super.key,
    required this.userId
  });
  final String userId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        children: [
          Expanded(
            child: Column(
              children: [
                const SizedBox(height: 30,),
                _TitleText(), 
                const SizedBox(height: 30,),
                _Inputs(),
                Spacer(),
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

class _TitleText extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSecondTime = ref.watch(boolValueProvider(BoolValueFamilies.setPinCodeFirst));
    return Column(
      spacing: 10,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 15),
          child: Text(
            isSecondTime 
              ? 'Confirm PIN Code'
              : 'Set PIN Code', 
            style: TextStyle(fontSize: 28, color: AppColors.text,),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 67),
          child: Text(
            'Fill in a 6 -digit password to increase account security',
            style: TextStyle(fontSize: 14, color: AppColors.grey8F,),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _Inputs extends ConsumerWidget {
  const _Inputs();

  onSubmit(WidgetRef ref) async {}

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(inputProvider(InputFamilies.setPinCodeFirst), (_, __) {});
    ref.listen(inputProvider(InputFamilies.setPinCodeAgain), (_, __) {});

    final isSecondTimes = ref.watch(boolValueProvider(BoolValueFamilies.setPinCodeFirst));
    final provider = isSecondTimes 
      ? inputProvider(InputFamilies.setPinCodeAgain)
      : inputProvider(InputFamilies.setPinCodeFirst);
    final text = ref.watch(provider);
    final error = ref.watch(stringValueProvider(StringValueFamilies.setPincodeError));

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 26),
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

class _ErrorText extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(stringValueProvider(StringValueFamilies.setPincodeError));
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 26),
      child: Text(
        error,
        style: TextStyle(fontSize: 14, color: Colors.red),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _SubmitButton extends ConsumerWidget {
  onSubmit(WidgetRef ref) async {
    final isSecondTimes = ref.read(boolValueProvider(BoolValueFamilies.setPinCodeFirst));
    if (!isSecondTimes) {
      ref.read(boolValueProvider(BoolValueFamilies.setPinCodeFirst).notifier).toggle();
      return;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSecondTimes = ref.watch(boolValueProvider(BoolValueFamilies.setPinCodeFirst));
    final provider = isSecondTimes 
      ? inputProvider(InputFamilies.setPinCodeAgain)
      : inputProvider(InputFamilies.setPinCodeFirst);
    final text = ref.watch(provider);
    final loading = ref.watch(boolValueProvider(BoolValueFamilies.setPinCodeLoading));
    
    final state = switch (loading) {
      true => ButtonState.loading,
      _ => text.length == 6
        ? ButtonState.enabled 
        : ButtonState.disabled,
    };

    return StateButton(
      label: 'Next', 
      state: state,
      margin: EdgeInsets.symmetric(horizontal: 67),
      onPressed: () => onSubmit(ref),
    );
  }
}

class _Keyboard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSecondTime = ref.watch(boolValueProvider(BoolValueFamilies.setPinCodeFirst));
    final provider = isSecondTime 
      ? inputProvider(InputFamilies.setPinCodeAgain)
      : inputProvider(InputFamilies.setPinCodeFirst);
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
            ? Border.all(color: Color(0xFFD70000))
            : (hasFocus ? Border.all(color: AppColors.primary) : null),
        ),
        child: char != null
          ? Center(child: Text(char!, style: TextStyle(fontSize: 22),),)
          : null,
      ),
    );
  }
}