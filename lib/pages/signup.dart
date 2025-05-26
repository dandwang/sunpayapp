import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/widgets/views.dart';

import '../models/web.dart';
import '../providers/me.dart';
import '../providers/objects.dart';
import '../providers/values.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../widgets/input.dart';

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
                Text('English', style: textStyle?.copyWith(color: AppColors.grey8F),),
                Icon(Icons.arrow_drop_down, size: 18, color: AppColors.grey8F,),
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
          decoration: BoxDecoration(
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
      padding: EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset('assets/sign_logo.png'),
          TitleTile('Sign Up'),
        ],
      ),
    );
  }
}

class _PhoneNumberInput extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = inputProvider(InputFamilies.signupPhoneNumber);
    ref.listen(provider, (_, __) {});
    return TextInputView(
      title: 'Phone Number',
      placeholder: 'Enter phone number', 
      keyboardType: TextInputType.phone,
      leading: TextButton(
        onPressed: () {}, 
        child: Row(
          children: [
            Text('+852', style: Theme.of(context).textTheme.bodyMedium,),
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

class _Agreement extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: AppColors.grey8F
    );
    final loading = ref.watch(boolValueProvider(BoolValueFamilies.signupLoading));

    final provider = boolValueProvider(BoolValueFamilies.userAgreementChecked);
    final agreed = ref.watch(provider);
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
          Text('Agree to the user agreement', style: textStyle,)
        ],
      ), 
      onPressed: () {
        if (loading) {
          return;
        }
        ref.read(provider.notifier).set(!agreed);
      },
    );
  }
}

class _SubmitButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phoneNumber = ref.watch(inputProvider(InputFamilies.signupPhoneNumber));
    final agreed = ref.watch(boolValueProvider(BoolValueFamilies.userAgreementChecked));

    final isEmpty = phoneNumber.isEmpty || !agreed;
    final loading = ref.watch(boolValueProvider(BoolValueFamilies.signupLoading));
    final state = loading
      ? ButtonState.loading
      : (isEmpty ? ButtonState.disabled : ButtonState.enabled);
    return StateButton(
      label: 'Next', 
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