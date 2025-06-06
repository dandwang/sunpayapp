import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/providers/values.dart';

import '../common/utils/text.dart';
import '../providers/me.dart';
import '../utils/colors.dart';
import '../widgets/input_phone_number.dart';

class VerifyPhoneNumberPage extends ConsumerWidget {
  const VerifyPhoneNumberPage({super.key});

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
            makeText('手机号', size: AppFontSize.mediumLarge),
            const SizedBox(height: 8),
            InputPhoneNumber(
              countryCodeProvider: _countryCodeProvider,
              phoneNumberProvider: _phoneNumberProvider,
              initialPhoneNumber: me?.phoneNumber ?? '',
            ),
          ],
        ),
      ),
    );
  }

  InputProvider get _phoneNumberProvider =>
      inputProvider(InputClan.verifyPhoneNumber);
  StringValueProvider get _countryCodeProvider =>
      stringValueProvider(StringValueClan.countryCodeOnVerifyingPhoneNumber);
}
