import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
    final countryCode = ref.watch(
      countryCodeProvider(CountryCodeFamilies.selected),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('注册')),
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
                      inputProvider: inputProvider(
                        InputFamilies.signupPhoneNumber,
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
                        InputFamilies.signupVerificationCode,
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
            _spacer,
            _subtitle(text: '邀请码'),
            _inputDecorator(
              child: InputWidget(
                inputProvider: inputProvider(InputFamilies.invitationCode),
                hintText: '请输入邀请码（非必填）',
              ),
            ),
            _spacer,
            ListTileTheme(
              controlAffinity: ListTileControlAffinity.leading,
              horizontalTitleGap: 0.0,
              child: CheckboxListTile(
                title: Row(
                  children: [
                    const Text('勾选代表同意'),
                    TextButton(
                      onPressed: () {
                        context.pushNamed(
                          AppRoute.web.name,
                          extra: const Web(
                            title: '用户协议',
                            url: 'https://baidu.com',
                          ),
                        );
                      },
                      style: ButtonStyle(
                        padding: WidgetStateProperty.all(EdgeInsets.zero),
                      ),
                      child: const Text(
                        '用户协议',
                        style: TextStyle(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
                contentPadding: const EdgeInsets.all(0),
                value: ref.watch(
                  boolValueProvider(BoolValueFamilies.userAgreementChecked),
                ),
                onChanged:
                    (value) => ref
                        .read(
                          boolValueProvider(
                            BoolValueFamilies.userAgreementChecked,
                          ).notifier,
                        )
                        .set(value ?? false),
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: const _FloatingBottom(),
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

class _FloatingBottom extends ConsumerWidget {
  const _FloatingBottom();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countryCode = ref.watch(
      countryCodeProvider(CountryCodeFamilies.selected),
    );
    final phoneNumber = ref.watch(
      inputProvider(InputFamilies.signupPhoneNumber),
    );
    final verificationCode = ref.watch(
      inputProvider(InputFamilies.signupVerificationCode),
    );
    final invitationCode = ref.watch(
      inputProvider(InputFamilies.invitationCode),
    );
    final userAgreementChecked = ref.watch(
      boolValueProvider(BoolValueFamilies.userAgreementChecked),
    );
    final enabled =
        countryCode != null &&
        phoneNumber.isNotEmpty &&
        verificationCode.isNotEmpty &&
        userAgreementChecked;
    return ListView(
      shrinkWrap: true,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('已有账号，'),
            TextButton(
              onPressed: () {
                context.pushNamed(AppRoute.login.name);
              },
              style: ButtonStyle(
                padding: WidgetStateProperty.all(EdgeInsets.zero),
              ),
              child: const Text(
                '立即登录',
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.blueAccent,
                  decorationThickness: 2,
                ),
              ),
            ),
          ],
        ),
        BottomFloatingButton(
          onPressed:
              enabled
                  ? () {
                    ref
                        .read(meProvider.notifier)
                        .signup(
                          countryCode: countryCode.dialCode!,
                          phoneNumber: phoneNumber,
                          verificationCode: verificationCode,
                          invitationCode: invitationCode,
                        );
                  }
                  : null,
          child: const Text('注册'),
        ),
      ],
    );
  }
}
