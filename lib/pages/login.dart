import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/views.dart';

import '../providers/values.dart';
import '../providers/objects.dart';
import '../widgets/buttons.dart';
import '../widgets/input.dart';
import '../providers/me.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        leadingWidth: 200,
        backgroundColor: Colors.transparent,
        leading: CupertinoButton(
          onPressed: () {}, 
          padding: EdgeInsets.only(left: 15),
          child: Row(
            spacing: 5,
            children: [
              Image.asset('assets/contact_us.png'),
              Text('Contact Us', style: textStyle,)
            ],
          ),
        ),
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
                _SigninLogo(),
                const SizedBox(height: 30),
                _PhoneNumberInput(),
                const SizedBox(height: 20),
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
      padding: EdgeInsets.symmetric(horizontal: 15),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset('assets/sign_logo.png'),
          TitleTile('Sign In'),
        ],
      ),
    );
  }
}

class _PhoneNumberInput extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = inputProvider(InputFamilies.loginPhoneNumber);
    ref.listen(provider, (_, __) {});
    final readOnly = ref.watch(boolValueProvider(BoolValueFamilies.signinLoading));
    return TextInputView(
      title: 'Phone Number',
      placeholder: 'Enter phone number', 
      keyboardType: TextInputType.phone,
      readOnly: readOnly,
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

class _PasswordInput extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = inputProvider(InputFamilies.loginPassword);
    ref.listen(provider, (_, __) {});
    final readOnly = ref.watch(boolValueProvider(BoolValueFamilies.signinLoading));
    return TextInputView(
      title: 'Password',
      placeholder: 'Enter password', 
      readOnly: readOnly,
      trailing: IconButton(
        onPressed: () {}, 
        icon: Icon(Icons.visibility, size: 18,)
      ),
      onChanged: (text) {
        ref.read(provider.notifier).set(text);
      }
    );
  }
}

class _SubmitButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phoneNumber = ref.watch(inputProvider(InputFamilies.loginPhoneNumber));
    final password = ref.watch(inputProvider(InputFamilies.loginPassword));
    final isEmpty = phoneNumber.isEmpty || password.isEmpty;
    final loading = ref.watch(boolValueProvider(BoolValueFamilies.signinLoading));
    final state = loading
      ? ButtonState.loading
      : (isEmpty ? ButtonState.disabled : ButtonState.enabled);
    return StateButton(
      label: 'Sign In', 
      state: state,
      onPressed: () {

      },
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
          padding: EdgeInsets.only(right: 15),
          sizeStyle: CupertinoButtonSize.small,
          child: Text(
            'Forget Password?',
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
          Text('Sign up ', style: textStyle?.copyWith(color: AppColors.primary,),),
          Text('new account', style: textStyle?.copyWith(color: AppColors.grey8F,),),
        ],
      ), 
      onPressed: () {
        context.goNamed(AppRoute.signup.name);
      },
    );
  }
}