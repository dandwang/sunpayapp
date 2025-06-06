import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/widgets/input.dart';

import '../common/utils/text.dart';
import '../providers/apis.dart';
import '../providers/me.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../widgets/wrappers.dart';
import 'country_picker.dart';

class VerifyPhoneNumberPage extends ConsumerWidget {
  const VerifyPhoneNumberPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    final phoneNumberProvider = inputProvider(InputClan.verifyPhoneNumber);
    final phoneNumber = ref.watch(phoneNumberProvider);
    final countryCode = ref.watch(_countryCodeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('修改手机号')),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('验证手机号'),
            ),
            BoxWrapper(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.only(left: 16),
              backgroundColor: const Color(0xFFE0E0E0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () async {
                      final country = await showCountryPicker(
                        context: ref.context,
                        selectedCountry: countryCode ?? '+855',
                      );
                      if (country != null) {
                        ref.read(_countryCodeProvider.notifier).set(country.code);
                      }
                    },
                    child: Row(
                      children: [
                        makeText(countryCode, size: AppFontSize.medium),
                        const Icon(
                          Icons.keyboard_arrow_down,
                          size: 18,
                          color: AppColors.text,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(color: AppColors.text, width: 1, height: 20),
                  Expanded(
                    child: InputWidget(
                      inputProvider: phoneNumberProvider,
                      initialText: me?.phoneNumber ?? '',
                      isDense: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  StringValueProvider get _countryCodeProvider => stringValueProvider(StringValueClan.countryCode);
}
