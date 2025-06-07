import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/providers/values.dart';

import '../common/utils/text.dart';
import '../pages/country_picker.dart';
import '../utils/colors.dart';
import 'input.dart';
import 'wrappers.dart';

class InputPhoneNumber extends ConsumerWidget {
  final StringValueProvider countryCodeProvider;
  final InputProvider phoneNumberProvider;
  final String initialPhoneNumber;
  const InputPhoneNumber({
    super.key,
    required this.countryCodeProvider,
    required this.phoneNumberProvider,
    this.initialPhoneNumber = '',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(phoneNumberProvider);
    final countryCode = ref.watch(countryCodeProvider);
    return BoxWrapper(
      padding: const EdgeInsets.only(left: 16),
      backgroundColor: AppColors.backgroundInput,
      child: Row(
        children: [
          GestureDetector(
            onTap: () async {
              final country = await showCountryPicker(
                context: ref.context,
                selectedCountry: countryCode,
              );
              if (country != null) {
                ref.read(countryCodeProvider.notifier).set(country.code);
              }
            },
            child: Row(
              children: [
                makeText('+$countryCode', size: AppFontSize.medium),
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
              initialText: initialPhoneNumber,
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }
}
