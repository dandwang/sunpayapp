import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/pages/country_picker.dart';
import 'package:sunpay/pages/pin_code_verify.dart';
import 'package:sunpay/pages/set_password.dart';
import 'package:sunpay/pages/verification_code.dart';
import 'package:sunpay/providers/apis.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/sms_verify.dart';
import 'package:sunpay/widgets/views.dart';

mixin _Providers {
  StringValueProvider get telCodeProvider => stringValueProvider(StringValueClan.countryCode);
  InputProvider get telNoProvider => inputProvider(InputClan.forgotPasswordPhoneNumber);
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueClan.forgotPasswordLoading);
}

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({ super.key, });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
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
                child: TitleTile(t.forgetPassword.title),
              ),
              const SizedBox(height: 30),
              _PhoneNumberInput(),
              const SizedBox(height: 70),
              _SubmitButton(),
            ],
          ),
        ),
      ),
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
    final loading = ref.watch(loadingProvider);
    final countryCode = ref.watch(telCodeProvider);
    return TextInputView(
      title: t.forgetPassword.phoneNumber,
      placeholder: t.forgetPassword.pPhoneNumber, 
      keyboardType: TextInputType.phone,
      readOnly: loading,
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

class _SubmitButton extends ConsumerWidget with _Providers {

  onSubmit(WidgetRef ref) async {
    FocusManager.instance.primaryFocus?.unfocus();
    var telCode = ref.read(telCodeProvider);
    final telNo = ref.read(telNoProvider);
    try {
      ref.read(loadingProvider.notifier).set(true);
      await ref.read(apiCheckUserExistProvider(telCode: telCode, telNo: telNo).future);
      ref.read(loadingProvider.notifier).set(false);
      showToast(t.forgetPassword.notExist);
      return;
    } catch (e) {
      /// Nothing todo
    }
    try {
      ref.read(loadingProvider.notifier).set(true);
      final verified = await startSMSVerify(ref.context, telNo: telNo, telCode: telCode);
      ref.read(loadingProvider.notifier).set(false);
      if (verified != true) {
        return;
      }
      var code = await showVerificationCodePage(
        ref.context,
        telCode: telCode,
        telNo: telNo,
      );
      if (code == null) {
        return;
      }
      code = await showPinCodeVerify(
        ref.context,
        telCode: telCode,
        telNo: telNo,
      );
      if (code == null) {
        return;
      }
      final options = {
        'mobileArea': telCode,
        'mobileNo': telNo,
        'payPassword': code
      };
      final succeed = await showPasswordSetting(ref.context, options);
      if (succeed == true) {
        ref.context.goNamed(AppRoute.login.name);
      }
    } catch (e) {
      showErrorToast(e);
      ref.read(loadingProvider.notifier).set(false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(loadingProvider);
    final telNo = ref.watch(telNoProvider);
    final disabled = telNo.isEmpty;
    final state = switch (loading) {
      true => ButtonState.loading,
      _ => disabled ? ButtonState.disabled : ButtonState.enabled
    };
    return StateButton(
      label: t.common.next, 
      state: state,
      onPressed: () => onSubmit(ref),
    );
  }
}