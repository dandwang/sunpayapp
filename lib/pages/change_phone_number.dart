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

class ChangePhoneNumberPage extends ConsumerWidget {
  final bool isNewPhoneNumberPage;
  const ChangePhoneNumberPage({super.key, required this.isNewPhoneNumberPage});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    final phoneNumber = ref.watch(_phoneNumberProvider);
    final countryCode = ref.watch(_countryCodeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('修改手机号')),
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
            makeText(
              isNewPhoneNumberPage ? '新的手机号' : '当前手机号',
              size: AppFontSize.mediumLarge,
            ),
            const SizedBox(height: 8),
            InputPhoneNumber(
              countryCodeProvider: _countryCodeProvider,
              phoneNumberProvider: _phoneNumberProvider,
              initialPhoneNumber: isNewPhoneNumberPage ? '' : me?.phoneNumber ?? '',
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
                if (isNewPhoneNumberPage) {
                  // verify PIN code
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
                } else {
                  // go to verify new phone number
                  context.pushNamed(
                    AppRoute.changePhoneNumber.name,
                    queryParameters: {
                      AppRouteQueryParameter.isNew.name: 'true',
                    },
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  InputProvider get _phoneNumberProvider => inputProvider(
    isNewPhoneNumberPage ? InputClan.newPhoneNumber : InputClan.oldPhoneNumber,
  );
  StringValueProvider get _countryCodeProvider => stringValueProvider(
    isNewPhoneNumberPage
        ? StringValueClan.countryCodeOnNewPhoneNumber
        : StringValueClan.countryCodeOnOldPhoneNumber,
  );
}
