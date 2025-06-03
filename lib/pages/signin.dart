import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/extensions/sign_mixin.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/models/apis.dart';
import 'package:sunpay/pages/country_picker.dart';
import 'package:sunpay/providers/me.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/views.dart';

import '../providers/values.dart';
import '../widgets/buttons.dart';

mixin _Providers {
  StringValueProvider get telCodeProvider => stringValueProvider(StringValueFamilies.countryCode);
  InputProvider get telNoProvider => inputProvider(InputFamilies.loginPhoneNumber);
  InputProvider get passwordProvider => inputProvider(InputFamilies.loginPassword);
  BoolValueProvider get passwordVisible => boolValueProvider(BoolValueFamilies.signinPasswordVisible);
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueFamilies.signinLoading);
}

class SigninPage extends StatelessWidget with SignMixin {
  const SigninPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        leadingWidth: 200,
        backgroundColor: Colors.transparent,
        leading: contactUsButton,
        actions: [languageButton,],
      ),
      backgroundColor: Colors.white,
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
                _SigninLogo(),
                const SizedBox(height: 30),
                _PhoneNumberInput(),
                _PasswordInput(),
                const SizedBox(height: 50),
                _SubmitButton(),
                const SizedBox(height: 5),
                _ForgotPassword(),
                const SizedBox(height: 20,),
                _SignUp()
              ],
            ),
          ),
        ),
      )
    );
  }
}

class _SigninLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
     return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset('assets/sign_logo.png'),
          TitleTile(context.t.sign.signin),
        ],
      ),
    );
  }
}

class _PhoneNumberInput extends ConsumerWidget with _Providers {
  onCountryPick(WidgetRef ref) async {
    final countryCode = ref.read(telCodeProvider);
    final selectedCountry = countryCode.isEmpty ? '+855' : countryCode;
    final country = await showCountryPicker(
      context: ref.context,
      selectedCountry: selectedCountry
    );
    if (country != null) {
      ref.read(telCodeProvider.notifier).set(country.code);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(telNoProvider, (_, __) {});
    final readOnly = ref.watch(loadingProvider);

    final countryCode = ref.watch(telCodeProvider);
    var code = countryCode.isEmpty ? '+855' : countryCode;

    return TextInputView(
      title: context.t.sign.phoneNumber,
      placeholder: context.t.sign.pPhoneNumber, 
      keyboardType: TextInputType.phone,
      readOnly: readOnly,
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
        ref.read(telNoProvider.notifier).set(text);
      }
    );
  }
}

class _PasswordInput extends ConsumerWidget with _Providers, SignMixin {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(passwordProvider, (_, __) {});
    final readOnly = ref.watch(loadingProvider);
    final visible = ref.watch(passwordVisible);
    return TextInputView(
      title: context.t.sign.password,
      placeholder: context.t.sign.pPassword, 
      readOnly: readOnly,
      obscureText: !visible,
      trailing: buildVisibleButton(
        visible: visible,
        onPressed: () {
          ref.read(passwordVisible.notifier).set(!visible);
        }
      ),
      onChanged: (text) {
        ref.read(passwordProvider.notifier).set(text);
      }
    );
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {

  onSubmit(WidgetRef ref) async {
    var telCode = ref.read(telCodeProvider);
    if (telCode.isEmpty) {
      telCode = '+855';
    }
    final telNo = ref.read(telNoProvider);
    final password = ref.read(passwordProvider);
    final params = SigninParams(telCode: telCode, telNo: telNo, password: password);
    try {
      ref.read(loadingProvider.notifier).set(true);
      await ref.read(meProvider.notifier).login(params);
    } catch (e) {
      showToast('$e');
      ref.read(loadingProvider.notifier).set(false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phoneNumber = ref.watch(telNoProvider);
    final password = ref.watch(passwordProvider);
    final loading = ref.watch(loadingProvider);
    final isEmpty = phoneNumber.isEmpty || password.isEmpty;
    final state = loading
      ? ButtonState.loading
      : (isEmpty ? ButtonState.disabled : ButtonState.enabled);
    return StateButton(
      label: context.t.sign.signin, 
      state: state,
      onPressed: () => onSubmit(ref),
    );
  }
}

class _ForgotPassword extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        CupertinoButton(
          padding: const EdgeInsets.only(right: 15),
          sizeStyle: CupertinoButtonSize.small,
          child: Text(
            context.t.sign.forgetPassword,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.primary
            ),
          ), 
          onPressed: () {
            context.goNamed(AppRoute.forgotPassword.name);
          },
        )
      ],
    );
  }
}

class _SignUp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    return CupertinoButton(
      padding: EdgeInsets.zero,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            context.t.sign.signup, 
            style: textStyle?.copyWith(color: AppColors.primary,),
          ),
          Text(
            context.t.sign.newAccount, 
            style: textStyle?.copyWith(color: AppColors.grey8F,),
          ),
        ],
      ), 
      onPressed: () {
        context.goNamed(AppRoute.signup.name);
      },
    );
  }
}