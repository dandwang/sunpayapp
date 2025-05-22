import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/values.dart';
import '../providers/objects.dart' show CountryCodeFamilies, countryCodeProvider;
import '../widgets/buttons.dart' show BottomFloatingButton, VerificationCodeButton;
import '../widgets/input.dart';
import '../providers/me.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countryCode = ref.watch(
      countryCodeProvider(CountryCodeFamilies.selected),
    );
    final phoneNumber = ref.watch(inputProvider(InputFamilies.loginPhoneNumber));
    final verificationCode = ref.watch(
      inputProvider(InputFamilies.loginVerificationCode),
    );
    final enabled =
        countryCode != null &&
        phoneNumber.isNotEmpty &&
        verificationCode.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('登录')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          shrinkWrap: true,
          children: [
            _subtitle(text: '手机号'),
            _inputDecorator(
              child: Row(
                children: [
                  CountryCodePicker(
                    onChanged: (value) {
                      ref
                          .read(
                            countryCodeProvider(
                              CountryCodeFamilies.selected,
                            ).notifier,
                          )
                          .set(value);
                    },
                    initialSelection: countryCode?.dialCode,
                    favorite: ['+84'],
                  ),
                  Expanded(
                    child: InputWidget(
                      inputProvider: inputProvider(InputFamilies.loginPhoneNumber),
                      initialText: ref.watch(
                        inputProvider(InputFamilies.signupPhoneNumber),
                      ),
                      hintText: '请输入手机号',
                      updateProviderOnChanged: true,
                    ),
                  ),
                ],
              ),
            ),
            _spacer,
            _subtitle(text: '验证码'),
            _inputDecorator(
              child: Row(
                children: [
                  Expanded(
                    child: InputWidget(
                      inputProvider: inputProvider(
                        InputFamilies.loginVerificationCode,
                      ),
                      initialText: ref.watch(
                        inputProvider(InputFamilies.signupVerificationCode),
                      ),
                      hintText: '请输入验证码',
                      updateProviderOnChanged: true,
                    ),
                  ),
                  VerificationCodeButton(
                    preCountdownHandler: () => Future.value(true),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: BottomFloatingButton(
        onPressed:
            enabled
                ? () {
                  ref
                      .read(meProvider.notifier)
                      .login(
                        countryCode: countryCode.dialCode!,
                        phoneNumber: phoneNumber,
                        verificationCode: verificationCode,
                      );
                }
                : null,
        child: const Text('登录'),
      ),
    );
  }

  Widget _inputDecorator({required Widget child}) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );

  Widget _subtitle({required String text}) =>
      ListTile(title: Text(text), contentPadding: EdgeInsets.zero);

  Widget get _spacer => const SizedBox(height: 8);
}
