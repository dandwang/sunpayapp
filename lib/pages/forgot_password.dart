import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/pages/country_picker.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/views.dart';

mixin _Providers {
  StringValueProvider get countryProvider => stringValueProvider(StringValueFamilies.countryCode);
  InputProvider get phoneNumberProvider => inputProvider(InputFamilies.forgotPasswordPhoneNumber);
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueFamilies.forgotPasswordLoading);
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
    final countryCode = ref.read(countryProvider);
    final selectedCountry = countryCode.isEmpty ? '+855' : countryCode;
    final country = await showCountryPicker(
      context: ref.context,
      selectedCountry: selectedCountry
    );
    if (country != null) {
      ref.read(countryProvider.notifier).set(country.code);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(phoneNumberProvider, (_, __) {});
    final loading = ref.watch(loadingProvider);

    final countryCode = ref.watch(countryProvider);
    var code = countryCode.isEmpty ? '+855' : countryCode;

    return TextInputView(
      title: t.forgetPassword.phoneNumber,
      placeholder: t.forgetPassword.pPhoneNumber, 
      keyboardType: TextInputType.phone,
      readOnly: loading,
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

class _SubmitButton extends ConsumerWidget with _Providers {

  onSubmit(WidgetRef ref) async {
    final country = ref.read(countryProvider);
    final telNumber = ref.read(phoneNumberProvider);
    ref.context.pushNamed(
      AppRoute.verificationCode.name, 
      extra: {
        'telCode': country, 
        'telNumber': telNumber,
        'routeChain': [AppRoute.pinCodeVerify, AppRoute.setPassword],
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(loadingProvider);
    final phoneNumber = ref.watch(phoneNumberProvider);
    final disabled = phoneNumber.isEmpty;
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