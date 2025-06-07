import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/pages/verify_phone_number.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/buttons.dart';

import '../providers/me.dart';
import '../utils/colors.dart';

class PhoneNumberPage extends ConsumerWidget {
  final _showPlainPhoneNumberNotifier = ValueNotifier(false);

  PhoneNumberPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('手机号')),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const SizedBox(height: 60),
            const Text(
              '绑定的手机号',
              style: TextStyle(color: AppColors.text2),
              textAlign: TextAlign.center,
            ),
            ValueListenableBuilder(
              valueListenable: _showPlainPhoneNumberNotifier,
              builder: (_, showPlainPhoneNumber, _) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      showPlainPhoneNumber
                          ? me?.countryPhoneNumber ?? ''
                          : me?.desensitizedPhoneNumber ?? '',
                    ),
                    IconButton(
                      onPressed: () {
                        _showPlainPhoneNumberNotifier.value =
                            !_showPlainPhoneNumberNotifier.value;
                      },
                      icon: SvgPicture.asset(
                        showPlainPhoneNumber
                            ? 'assets/eye_opened.svg'
                            : 'assets/eye_closed.svg',
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 100),
            ActionButton(
              text: '修改手机号',
              margin: const EdgeInsets.symmetric(horizontal: 16),
              onPressed: () {
                context.pushNamed(
                  AppRoute.verifyPhoneNumber.name,
                  extra: VerifyPhoneNumberReason.changePhoneNumberVerifyOldPhoneNumber
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
