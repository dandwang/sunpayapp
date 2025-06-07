import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/widgets/buttons.dart';

import '../common/utils/text.dart';
import '../providers/me.dart';
import '../utils/colors.dart';
import '../utils/dialogs.dart';
import '../utils/routes.dart';
import '../widgets/input_phone_number.dart';
import 'pin_code_verify.dart';
import 'verification_code.dart';
import 'verify_password.dart';

enum VerifyPhoneNumberReason {
  changePhoneNumberVerifyOldPhoneNumber,
  changePhoneNumberVerifyNewPhoneNumber,
  changePinCodeVerifyPhoneNumber;

  String get title => switch (this) {
    VerifyPhoneNumberReason.changePhoneNumberVerifyOldPhoneNumber => '修改手机号',
    VerifyPhoneNumberReason.changePhoneNumberVerifyNewPhoneNumber => '修改手机号',
    VerifyPhoneNumberReason.changePinCodeVerifyPhoneNumber => '修改PIN码',
  };

  String get description => switch (this) {
    VerifyPhoneNumberReason.changePhoneNumberVerifyOldPhoneNumber => '当前手机号',
    VerifyPhoneNumberReason.changePhoneNumberVerifyNewPhoneNumber => '新手机号',
    VerifyPhoneNumberReason.changePinCodeVerifyPhoneNumber => '手机号',
  };

  InputProvider get phoneNumberProvider => switch (this) {
    VerifyPhoneNumberReason.changePhoneNumberVerifyOldPhoneNumber =>
      inputProvider(InputClan.verifyOldPhoneNumber),
    VerifyPhoneNumberReason.changePhoneNumberVerifyNewPhoneNumber =>
      inputProvider(InputClan.verifyNewPhoneNumber),
    VerifyPhoneNumberReason.changePinCodeVerifyPhoneNumber => inputProvider(
      InputClan.verifyPhoneNumber,
    ),
  };

  StringValueProvider get countryCodeProvider => switch (this) {
    VerifyPhoneNumberReason.changePhoneNumberVerifyOldPhoneNumber =>
      stringValueProvider(StringValueClan.countryCodeOnVerifyOldPhoneNumber),
    VerifyPhoneNumberReason.changePhoneNumberVerifyNewPhoneNumber =>
      stringValueProvider(StringValueClan.countryCodeOnVerifyNewPhoneNumber),
    VerifyPhoneNumberReason.changePinCodeVerifyPhoneNumber =>
      stringValueProvider(StringValueClan.countryCodeOnVerifyPhoneNumber),
  };
}

class VerifyPhoneNumberPage extends ConsumerWidget {
  final VerifyPhoneNumberReason reason;
  
  const VerifyPhoneNumberPage({super.key, required this.reason});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    final countryCode = ref.watch(reason.countryCodeProvider);
    final phoneNumber = ref.watch(reason.phoneNumberProvider);
    return Scaffold(
      appBar: AppBar(title: Text(reason.title)),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            const SizedBox(height: 62),
            makeText('验证手机号', fontSize: 28, weight: AppFontWeight.medium),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 22,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 36),
            makeText(reason.description, size: AppFontSize.mediumLarge),
            const SizedBox(height: 8),
            InputPhoneNumber(
              countryCodeProvider: reason.countryCodeProvider,
              phoneNumberProvider: reason.phoneNumberProvider,
              initialPhoneNumber:
                  reason ==
                          VerifyPhoneNumberReason
                              .changePhoneNumberVerifyNewPhoneNumber
                      ? ''
                      : me?.phoneNumber ?? '',
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                child: makeText('不能接收短信?', color: AppColors.blue),
                onPressed: () {},
              ),
            ),
            const SizedBox(height: 36),
            ActionButton(
              text: '下一步',
              onPressed: () async {
                final verificationCode = await showVerificationCodePage(
                  context,
                  telCode: countryCode,
                  telNo: phoneNumber,
                );
                if (verificationCode == null) return;
                switch (reason) {
                  case VerifyPhoneNumberReason
                      .changePhoneNumberVerifyOldPhoneNumber:
                    // changePhoneNumber step 2: verify new phone number
                    context.pushNamed(
                      AppRoute.verifyPhoneNumber.name,
                      extra:
                          VerifyPhoneNumberReason
                              .changePhoneNumberVerifyNewPhoneNumber,
                    );
                  case VerifyPhoneNumberReason
                      .changePhoneNumberVerifyNewPhoneNumber:
                    // changePhoneNumber step 3: verify PIN code
                    final pinCode = await showPinCodeVerify(context);
                    if (pinCode == null) return;
                    final confirmed = await showAppDialog(
                      dissmissible: false,
                      closable: false,
                      isFilledButton: false,
                      titleText: '提示',
                      contentText: '成功修改手机号，请使用新的手机号登录',
                    );
                    if (confirmed ?? false) {
                      ref.read(meProvider.notifier).logout();
                    }
                  case VerifyPhoneNumberReason.changePinCodeVerifyPhoneNumber:
                    // changePinCode step 2: verify password
                    context.pushNamed(
                      AppRoute.verifyPassword.name,
                      extra: VerifyPasswordReason.changePinCode,
                    );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
