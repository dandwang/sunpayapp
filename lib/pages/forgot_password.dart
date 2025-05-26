import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/views.dart';

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({ super.key, });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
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
                padding: EdgeInsets.symmetric(horizontal: 15),
                child: TitleTile('Input your phone number'),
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

class _PhoneNumberInput extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = inputProvider(InputFamilies.forgotPasswordPhoneNumber);
    ref.listen(provider, (_, __) {});
    return TextInputView(
      title: 'Phone Number',
      placeholder: 'Enter phone number', 
      keyboardType: TextInputType.phone,
      leading: TextButton(
        onPressed: () {}, 
        child: Row(
          children: [
            Text('+855', style: Theme.of(context).textTheme.bodyMedium,),
            Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.text,)
          ],
        ),
      ),
      onChanged: (text) {
        ref.read(provider.notifier).set(text);
      }
    );
  }
}

class _SubmitButton extends ConsumerWidget {

  onSubmit(WidgetRef ref) async {
    final phoneNumber = ref.watch(inputProvider(InputFamilies.forgotPasswordPhoneNumber));
    ref.context.pushNamed(
      AppRoute.verificationCode.name, 
      extra: {
        'phoneNumber': phoneNumber,
        'routeChain': [AppRoute.pinCodeVerify, AppRoute.setName],
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(boolValueProvider(BoolValueFamilies.setNameLoading));
    final phoneNumber = ref.watch(inputProvider(InputFamilies.forgotPasswordPhoneNumber));
    final disabled = phoneNumber.isEmpty;
    final state = switch (loading) {
      true => ButtonState.loading,
      _ => disabled ? ButtonState.disabled : ButtonState.enabled
    };
    return StateButton(
      label: 'Next', 
      state: state,
      onPressed: () => onSubmit(ref),
    );
  }
}