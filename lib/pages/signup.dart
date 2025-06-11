import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/extensions/sign_mixin.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/models/apis.dart';
import 'package:sunpay/models/web.dart';
import 'package:sunpay/pages/country_picker.dart';
import 'package:sunpay/pages/set_name.dart';
import 'package:sunpay/pages/set_pin_code.dart';
import 'package:sunpay/pages/verification_code.dart';
import 'package:sunpay/providers/access_token.dart';
import 'package:sunpay/providers/apis.dart';
import 'package:sunpay/providers/dio.dart';
import 'package:sunpay/providers/locale.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/sms_verify.dart';
import 'package:sunpay/widgets/views.dart';

import '../providers/values.dart';
import '../widgets/buttons.dart';

mixin _Providers {
  StringValueProvider get telCodeProvider => stringValueProvider(StringValueClan.countryCode);
  InputProvider get telNoProvider => inputProvider(InputClan.signupPhoneNumber);
  BoolValueProvider get agreementProvider => boolValueProvider(BoolValueClan.userAgreementChecked);
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueClan.signupLoading);
}

class SignupPage extends StatelessWidget with SignMixin {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset('assets/sign_logo.png'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: TitleTile(context.t.sign.signup),
        ),
      ],
    );
  }
}

class _PhoneNumberInput extends ConsumerWidget with _Providers {

  onCountryPick(WidgetRef ref) async {
    final countryCode = ref.read(telCodeProvider);
    final country = await showCountryPicker(
      context: ref.context,
      selectedCountry: countryCode
    );
    if (country != null) {
      ref.read(telCodeProvider.notifier).set(country.code);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(telNoProvider, (_, __) {});
    final countryCode = ref.watch(telCodeProvider);
    return TextInputView(
      title: context.t.sign.phoneNumber,
      placeholder: context.t.sign.pPhoneNumber, 
      keyboardType: TextInputType.phone,
      ignoreError: true,
      autofocus: true,
      maxLength: 15,
      leading: TextButton(
        onPressed: () => onCountryPick(ref), 
        child: Row(
          children: [
            Text('+$countryCode', style: Theme.of(context).textTheme.bodyMedium,),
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

class _Agreement extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: AppColors.grey8F
    );
    final loading = ref.watch(loadingProvider);
    final agreed = ref.watch(agreementProvider);
    final color = agreed ? AppColors.primary : AppColors.grey8F;
    return Row(
      children: [
        const SizedBox(width: 15,),
        CupertinoButton(
          padding: EdgeInsets.zero,
          sizeStyle: CupertinoButtonSize.small,
          child: agreed
            ? Icon(Icons.check_circle, size: 14, color: color,)
            : Icon(Icons.circle_outlined, size: 14, color: color,),
          onPressed: () {
            if (loading) {
              return;
            }
            ref.read(agreementProvider.notifier).set(!agreed);
          },
        ),
        Text(
          context.t.sign.agreeTo, 
          style: textStyle,
        ),
        CupertinoButton(
          padding: EdgeInsets.zero,
          sizeStyle: CupertinoButtonSize.small,
          child: Text(
            '《${context.t.sign.userAgreement}》', 
            style: textStyle?.copyWith(color: AppColors.primary),
          ), 
          onPressed: () {
            final lang = ref.read(dioProvider).options.headers['lang'];
            final uri = 'https://dev-sunpay-h5-docs.paiops.com/setting/doc?type=2&lang=$lang';
            context.pushNamed(
              AppRoute.web.name, 
              extra: Web(
                title: context.t.sign.userAgreement, 
                url: uri.replaceAll('//', '/'),
              ),
            );
          },
        )
      ],
    );
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {

  onSubmit(WidgetRef ref) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final telCode = ref.read(telCodeProvider);
    final telNo = ref.read(telNoProvider);
    try {
      ref.read(loadingProvider.notifier).set(true);
      await ref.read(apiCheckUserExistProvider(telCode: telCode, telNo: telNo).future);
      ref.read(loadingProvider.notifier).set(false);
      final verified = await startSMSVerify(ref.context, telNo: telNo, telCode: telCode);
      if (verified != true) {
        return;
      }
      String? token;
      final smsCode = await showVerificationCodePage(
        ref.context, 
        telCode: telCode, 
        telNo: telNo,
        syncCallAfterVerified: (smsCode) async {
          try {
            final params = SignupParams(telCode: telCode, telNo: telNo, smsCode: smsCode);
            token = await ref.read(apiSignupProvider(params).future);
            showToast(ref.context.t.pinCodeTwice.signupSucceed);
            return true;
          } catch (e) {
            showErrorToast(e);
            return false;
          }
        }
      );
      if (smsCode == null) {
        return;
      }
      var succeed = await showNameSetting(ref.context, token: token!);
      if (succeed != true) {
        return;
      }
      succeed = await showPinCodeSetting(ref.context, token: token!);
      if (succeed == true) {
        ref.read(accessTokenProvider.notifier).set(token!);
        ref.context.goNamed(AppRoute.home.name);
      }
    } catch (e) {
      showErrorToast(e);
      ref.read(loadingProvider.notifier).set(false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final telNo = ref.watch(telNoProvider);
    final agreed = ref.watch(agreementProvider);
    final loading = ref.watch(loadingProvider);

    final isEmpty = telNo.length < 6 || !agreed;
    final state = loading
      ? ButtonState.loading
      : (isEmpty ? ButtonState.disabled : ButtonState.enabled);
    return StateButton(
      label: context.t.common.next, 
      state: state,
      onPressed: () => onSubmit(ref),
    );
  }
}