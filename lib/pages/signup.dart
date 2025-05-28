import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/widgets/views.dart';

import '../providers/values.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';

mixin _Providers {
  StringValueProvider get countryProvider => stringValueProvider(StringValueFamilies.countryCode);
  InputProvider get phoneNumberProvider => inputProvider(InputFamilies.signupPhoneNumber);
  BoolValueProvider get agreementProvider => boolValueProvider(BoolValueFamilies.userAgreementChecked);
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueFamilies.signupLoading);
}

class SignupPage extends ConsumerWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          CupertinoButton(
            onPressed: () {}, 
            child: Row(
              spacing: 5,
              children: [
                Image.asset('assets/earth.png'),
                Text(
                  context.t.languageSettings.en, 
                  style: textStyle?.copyWith(color: AppColors.grey8F),
                ),
                const Icon(Icons.arrow_drop_down, size: 18, color: AppColors.grey8F,),
              ],
            ),
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              alignment: Alignment.topCenter,
              fit: BoxFit.fitWidth,
              image: AssetImage('assets/sign_bg.png'),
            ),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SignupLogo(),
                const SizedBox(height: 30),
                _PhoneNumberInput(),
                _Agreement(),
                const SizedBox(height: 50),
                _SubmitButton(),
              ],
            ),
          ),
        ),
      )
    );
  }
}

class _SignupLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset('assets/sign_logo.png'),
          TitleTile(context.t.sign.signup),
        ],
      ),
    );
  }
}

class _PhoneNumberInput extends ConsumerWidget with _Providers {

  onCountryPick(WidgetRef ref) async {}

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(phoneNumberProvider, (_, __) {});
    final countryCode = ref.watch(countryProvider);
    var code = countryCode.isEmpty ? '+855' : countryCode;

    return TextInputView(
      title: context.t.sign.phoneNumber,
      placeholder: context.t.sign.pPhoneNumber, 
      keyboardType: TextInputType.phone,
      leading: TextButton(
        onPressed: () => onCountryPick(ref), 
        child: Row(
          children: [
            Text(code, style: Theme.of(context).textTheme.bodyMedium,),
            const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.text,)
          ],
        ),
      ),
      onChanged: (text) {
        ref.read(phoneNumberProvider.notifier).set(text);
      }
    );
  }
}

class _Agreement extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: AppColors.grey8F
    );
    final loading = ref.watch(loadingProvider);
    final agreed = ref.watch(agreementProvider);
    final color = agreed ? AppColors.primary : AppColors.grey8F;
    return CupertinoButton(
      padding: EdgeInsets.zero,
      sizeStyle: CupertinoButtonSize.small,
      child: Row(
        spacing: 5,
        children: [
          const SizedBox(width: 15,),
          if (agreed)
            Icon(Icons.check_circle, size: 14, color: color,)
          else
            Icon(Icons.circle_outlined, size: 14, color: color,),
          Text(context.t.sign.userAgreement, style: textStyle,)
        ],
      ), 
      onPressed: () {
        if (loading) {
          return;
        }
        ref.read(agreementProvider.notifier).set(!agreed);
      },
    );
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phoneNumber = ref.watch(phoneNumberProvider);
    final agreed = ref.watch(agreementProvider);
    final loading = ref.watch(loadingProvider);

    final isEmpty = phoneNumber.isEmpty || !agreed;
    final state = loading
      ? ButtonState.loading
      : (isEmpty ? ButtonState.disabled : ButtonState.enabled);
    return StateButton(
      label: context.t.common.next, 
      state: state,
      onPressed: () {
        context.pushNamed(
          AppRoute.verificationCode.name, 
          extra: {
            'phoneNumber': phoneNumber,
            'routeChain': [AppRoute.setName],
          },
        );
      },
    );
  }
}