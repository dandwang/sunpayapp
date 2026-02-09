import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../extensions/sign_mixin.dart';
import '../i18n/strings.g.dart';
import '../models/apis.dart';
import '../pages/country_picker.dart';
import '../pages/pin_code_verify.dart';
import '../pages/set_pin_code.dart';
import '../pages/verification_code.dart';
import '../providers/access_token.dart';
import '../providers/app_env.dart';
import '../providers/apis.dart';
import '../providers/inputs.dart';
import '../providers/local_auth.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/dialogs.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../widgets/sms_verify.dart';
import '../widgets/user.dart';
import '../widgets/views.dart';

mixin _Providers {
  StringValueProvider get telCodeProvider =>
      stringValueProvider(StringValueClan.countryCode);
  TextInputProvider get telNoProvider =>
      textInputProvider(TextInputClan.loginPhoneNumber);
  BoolValueProvider get showPasswordProvider =>
      boolValueProvider(BoolValueClan.signinShowPassword);
  TextInputProvider get passwordProvider =>
      textInputProvider(TextInputClan.loginPassword);
  BoolValueProvider get passwordVisible =>
      boolValueProvider(BoolValueClan.signinPasswordVisible);
  BoolValueProvider get loadingProvider =>
      boolValueProvider(BoolValueClan.signinLoading);
}

class SigninPage extends StatefulWidget {
  final String? reason;
  const SigninPage({super.key, this.reason});

  @override
  State<SigninPage> createState() => _SigninPageState();
}

class _SigninPageState extends State<SigninPage> with SignMixin {
  var _didShowReason = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Future(() {
      if (!_didShowReason && context.mounted && widget.reason != null) {
        _didShowReason = true;
        showAppDialog(
          context: context,
          titleText: t.common.tips,
          contentText: widget.reason,
        );
      }
    });
    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        leadingWidth: 200,
        backgroundColor: Colors.transparent,
        leading: contactUsButton,
        actions: [languageButton],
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
                const SizedBox(height: 20),
                _SubmitButton(),
                const SizedBox(height: 20),
                _SignUp(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SigninLogo extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final welcome = context.t.sign.signin;
    final envLabel = isEnvProd
        ? welcome
        : '$welcome【${ref.watch(currentEnvProvider).toUpperCase()} 环境】';
    return MultiTapTrigger(
      onTrigger: () {
        if (!isEnvProd) showEnvironmentDialog(context);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset('assets/sign_logo.png'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: TitleTile(envLabel),
          ),
        ],
      ),
    );
  }
}

class _PhoneNumberInput extends ConsumerWidget with _Providers {
  void onCountryPick(WidgetRef ref) async {
    final countryCode = ref.read(telCodeProvider);
    final country = await showCountryPicker(
      context: ref.context,
      selectedCountry: countryCode,
    );
    if (country != null) {
      ref.read(telCodeProvider.notifier).set(country.code);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(telNoProvider, (_, _) {
      ref.read(showPasswordProvider.notifier).set(false);
    });
    final readOnly = ref.watch(loadingProvider);
    final countryCode = ref.watch(telCodeProvider);
    return TextInputView(
      title: context.t.sign.phoneNumber,
      placeholder: context.t.sign.pPhoneNumber,
      keyboardType: TextInputType.phone,
      readOnly: readOnly,
      leading: TextButton(
        onPressed: () => onCountryPick(ref),
        child: Row(
          children: [
            Text(
              '+$countryCode',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 18,
              color: AppColors.text,
            ),
          ],
        ),
      ),
      onChanged: (text) {
        ref.read(telNoProvider.notifier).set(text);
      },
    );
  }
}

class _PasswordInput extends ConsumerStatefulWidget {
  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PasswordInputState();
}

class _PasswordInputState extends ConsumerState with _Providers, SignMixin {
  final textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    ref.listenManual(telNoProvider, (_, _) {
      textController.text = '';
      ref.read(passwordProvider.notifier).set('');
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(passwordProvider, (_, _) {});
    final showPassword = ref.watch(showPasswordProvider);
    final readOnly = ref.watch(loadingProvider);
    final visible = ref.watch(passwordVisible);
    return AnimatedOpacity(
      opacity: showPassword ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: Column(
        children: [
          TextInputView(
            controller: textController,
            title: context.t.sign.password,
            placeholder: context.t.sign.pPassword,
            readOnly: readOnly || !showPassword,
            obscureText: !visible,
            ignoreError: true,
            trailing: buildVisibleButton(
              visible: visible,
              onPressed: () {
                ref.read(passwordVisible.notifier).set(!visible);
              },
            ),
            onChanged: (text) {
              ref.read(passwordProvider.notifier).set(text);
            },
          ),
          // _ForgotPassword(enabled: showPassword),
        ],
      ),
    );
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {
  /// 验证码登录
  void onSubmit(WidgetRef ref) async {
    FocusManager.instance.primaryFocus?.unfocus();
    var telCode = ref.read(telCodeProvider);
    telCode = telCode.replaceAll('+', '');
    final telNo = ref.read(telNoProvider);

    /// always `false`
    final showPassword = ref.read(showPasswordProvider);

    /// 还没有检测密码
    if (!showPassword) {
      try {
        ref.read(loadingProvider.notifier).set(true);
        final provider = apiCheckUserSecurityProvider(
          telCode: telCode,
          telNo: telNo,
        );
        final userSecurity = await ref.read(provider.future);
        ref.read(loadingProvider.notifier).set(false);

        /// case1
        goVerifyRoutes(ref, telCode, telNo, userSecurity);
        // if (!userSecurity.existPayPassword) {
        //   goVerifyRoutes(ref, telCode, telNo, userSecurity);
        // } else {
        //   ref.read(showPasswordProvider.notifier).set(true);
        // }
      } catch (e) {
        showErrorToast(e);
        ref.read(loadingProvider.notifier).set(false);
      }
      return;
    }

    // /// case2
    // goPasswordRoutes(ref, telCode, telNo);
  }

  /// case1: 走验证码登录逻辑
  void goVerifyRoutes(
    WidgetRef ref,
    String telCode,
    String telNo,
    UserSecurity userSecurity,
  ) async {
    final verified = await startSMSVerify(
      ref.context,
      telNo: telNo,
      telCode: telCode,
    );
    if (!ref.context.mounted) return;
    if (verified == true) {
      String? token;
      final smsCode = await showVerificationCodePage(
        ref.context,
        title: t.verificationCode.login,
        telCode: telCode,
        telNo: telNo,
        syncCallAfterVerified: (smsCode) async {
          final params = SigninParams(
            telCode: telCode,
            telNo: telNo,
            smsCode: smsCode,
          );
          try {
            token = await ref.read(apiLoginProvider(params).future);
            return true;
          } catch (e) {
            showErrorToast(e);
            return false;
          }
        },
      );
      if (smsCode == null) return;
      if (!ref.context.mounted) return;
      // if (!userSecurity.existLoginPassword) {
      //   var succeed = await showNameSetting(ref.context, token: token!);
      //   if (succeed != true) {
      //     return;
      //   }
      // }
      bool? succeed = true;
      if (!userSecurity.existPayPassword) {
        succeed = await showPinCodeSetting(ref.context, token: token!);
      }
      if (!ref.context.mounted) return;
      if (succeed == true) {
        ref.read(shouldAuthOnHomePageProvider.notifier).set(false);
        ref.read(accessTokenProvider.notifier).set(token!);
        ref.context.goNamed(AppRoute.home.name);
      }
    }
  }

  /// case2: 走密码登录逻辑
  void goPasswordRoutes(WidgetRef ref, String telCode, String telNo) async {
    final password = ref.read(passwordProvider);
    final params = SigninParams(
      telCode: telCode.replaceAll('+', ''),
      telNo: telNo,
      password: password,
    );
    String? token;
    try {
      ref.read(loadingProvider.notifier).set(true);
      token = await ref.read(apiLoginProvider(params).future);
      ref.read(loadingProvider.notifier).set(false);
      final pinCode = await showPinCodeVerify(
        ref,
        telCode: telCode,
        telNo: telNo,
      );
      if (!ref.context.mounted) return;
      if (pinCode != null) {
        ref.read(shouldAuthOnHomePageProvider.notifier).set(false);
        ref.read(accessTokenProvider.notifier).set(token);
        ref.context.goNamed(AppRoute.home.name);
      }
    } catch (e) {
      showErrorToast(e);
      ref.read(loadingProvider.notifier).set(false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showPassword = ref.watch(showPasswordProvider);
    final phoneNumber = ref.watch(telNoProvider);
    final password = ref.watch(passwordProvider);
    final loading = ref.watch(loadingProvider);
    final isEmpty = showPassword
        ? phoneNumber.isEmpty || password.isEmpty
        : phoneNumber.isEmpty;
    final state = loading
        ? ButtonState.loading
        : (isEmpty ? ButtonState.disabled : ButtonState.enabled);
    return StateButton(
      label: showPassword ? context.t.sign.signin : context.t.common.next,
      state: state,
      onPressed: () => onSubmit(ref),
    );
  }
}

// class _ForgotPassword extends StatelessWidget {
//   const _ForgotPassword({required this.enabled});
//   final bool enabled;

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.end,
//       children: [
//         CupertinoButton(
//           padding: const EdgeInsets.only(right: 15),
//           sizeStyle: CupertinoButtonSize.small,
//           child: Text(
//             context.t.sign.forgetPassword,
//             style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//               color: AppColors.primary,
//               decoration: TextDecoration.underline,
//               decorationColor: AppColors.primary,
//             ),
//           ),
//           onPressed: () {
//             if (!enabled) {
//               return;
//             }
//             context.goNamed(AppRoute.forgotPassword.name);
//           },
//         ),
//       ],
//     );
//   }
// }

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
            style: textStyle?.copyWith(color: AppColors.primary),
          ),
          Text(
            context.t.sign.newAccount,
            style: textStyle?.copyWith(color: AppColors.grey8F),
          ),
        ],
      ),
      onPressed: () {
        context.goNamed(AppRoute.signup.name);
      },
    );
  }
}
