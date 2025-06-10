import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/pages/verify_password.dart';
import 'package:sunpay/providers/pin_code_auth_type.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/utils/sheets.dart';
import 'package:sunpay/widgets/sheets.dart';

import '../i18n/strings.g.dart';
import '../widgets/tiles.dart';
import '../widgets/wrappers.dart';
import 'pin_code_verify.dart';
import 'verify_phone_number.dart';

class SecuritySettingsPage extends ConsumerWidget {
  const SecuritySettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authType = ref.watch(pinCodeAuthTypeProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.me.security)),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            _boxWrapper(
              child: ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  AppListTile(
                    titleText: t.password.change,
                    hasDetail: true,
                    onTap: () async {
                      final pinCode = await showPinCodeVerify(context);
                      if (pinCode == null) return;
                      context.pushNamed(
                        AppRoute.verifyPassword.name,
                        extra: VerifyPasswordReason.changePassword,
                      );
                    },
                  ),
                  _divider,
                  AppListTile(
                    titleText: t.pin.change,
                    hasDetail: true,
                    onTap: () async {
                      context.pushNamed(
                        AppRoute.verifyPhoneNumber.name,
                        extra:
                            VerifyPhoneNumberReason
                                .changePinCodeVerifyPhoneNumber,
                      );
                    },
                  ),
                  _divider,
                  AppListTile(
                    titleText: t.pin.authTime.self,
                    trailingText: authType.description,
                    hasDetail: true,
                    onTap: () {
                      showAppSheet(
                        context,
                        builder: (_) => const PinCodeSheet(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _boxWrapper({required Widget child}) => BoxWrapper(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    child: child,
  );

  Widget get _divider =>
      const AppDivider(margin: EdgeInsets.symmetric(horizontal: 16));
}
