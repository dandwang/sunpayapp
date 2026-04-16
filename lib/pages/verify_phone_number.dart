import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/inputs.dart';
import '../providers/me.dart';
import '../providers/utils.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/dialogs.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../utils/sheets.dart';
import '../widgets/buttons.dart';
import '../widgets/inputs.dart';
import '../widgets/sheets.dart';
import '../widgets/sms_verify.dart';
import '../widgets/text.dart';
import 'pin_code_verify.dart';
import 'set_pin_code.dart';
import 'verification_code.dart';
import '/widgets/scaffolds.dart';

enum VerifyPhoneNumberReason {
  changePhoneNumberVerifyOldPhoneNumber,
  changePhoneNumberVerifyNewPhoneNumber,
  bakongPinVerifyPhoneNumber,
  changePinCodeVerifyPhoneNumber;

  String get title => switch (this) {
    VerifyPhoneNumberReason.changePhoneNumberVerifyOldPhoneNumber =>
      t.phone.change,
    VerifyPhoneNumberReason.changePhoneNumberVerifyNewPhoneNumber =>
      t.phone.change,
    VerifyPhoneNumberReason.changePinCodeVerifyPhoneNumber => t.pin.change,
    VerifyPhoneNumberReason.bakongPinVerifyPhoneNumber => t.pin.bakongPinVerifyPhoneNumber,
  };

  String get description => switch (this) {
    VerifyPhoneNumberReason.changePhoneNumberVerifyOldPhoneNumber =>
      t.phone.current,
    VerifyPhoneNumberReason.changePhoneNumberVerifyNewPhoneNumber =>
      t.phone.anew,
    VerifyPhoneNumberReason.changePinCodeVerifyPhoneNumber => t.phone.self,
    VerifyPhoneNumberReason.bakongPinVerifyPhoneNumber => t.phone.self,
  };

  bool get readOnly => switch (this) {
    VerifyPhoneNumberReason.changePhoneNumberVerifyOldPhoneNumber => true,
    VerifyPhoneNumberReason.changePhoneNumberVerifyNewPhoneNumber => false,
    VerifyPhoneNumberReason.changePinCodeVerifyPhoneNumber => true,
    VerifyPhoneNumberReason.bakongPinVerifyPhoneNumber => true,
  };

  TextInputProvider get phoneNumberProvider => switch (this) {
    VerifyPhoneNumberReason.changePhoneNumberVerifyOldPhoneNumber =>
      textInputProvider(TextInputClan.verifyOldPhoneNumber),
    VerifyPhoneNumberReason.changePhoneNumberVerifyNewPhoneNumber =>
      textInputProvider(TextInputClan.verifyNewPhoneNumber),
    VerifyPhoneNumberReason.changePinCodeVerifyPhoneNumber => textInputProvider(TextInputClan.verifyPhoneNumber),
    VerifyPhoneNumberReason.bakongPinVerifyPhoneNumber => textInputProvider(TextInputClan.bakongPinVerifyPhoneNumber),
  };

  StringValueProvider get countryCodeProvider => switch (this) {
    VerifyPhoneNumberReason.changePhoneNumberVerifyOldPhoneNumber =>
      stringValueProvider(StringValueClan.countryCodeOnVerifyOldPhoneNumber),
    VerifyPhoneNumberReason.changePhoneNumberVerifyNewPhoneNumber =>
      stringValueProvider(StringValueClan.countryCodeOnVerifyNewPhoneNumber),
    VerifyPhoneNumberReason.changePinCodeVerifyPhoneNumber =>
      stringValueProvider(StringValueClan.countryCodeOnVerifyPhoneNumber),
    VerifyPhoneNumberReason.bakongPinVerifyPhoneNumber =>
      stringValueProvider(StringValueClan.bakongPinVerifyPhoneNumber),
  };
}

class VerifyPhoneNumberPage extends ConsumerWidget {
  final VerifyPhoneNumberReason reason;
  final String? oldPinCode;

  const VerifyPhoneNumberPage({
    super.key,
    required this.reason,
    this.oldPinCode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).value;
    final countryCode = ref.watch(reason.countryCodeProvider);
    final phoneNumber = ref.watch(reason.phoneNumberProvider);
    return AppScaffold(
      appBar: ScaffoldAppBar(title: Text(reason.title)),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            const SizedBox(height: 62),
            AppText(t.phone.verify, fontSize: 28, weight: AppFontWeight.medium),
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
            AppText(reason.description, size: AppFontSize.mediumLarge),
            const SizedBox(height: 8),
            InputPhoneNumber(
              countryCodeProvider: reason.countryCodeProvider,
              phoneNumberProvider: reason.phoneNumberProvider,
              initialPhoneNumber:
                  reason == .changePhoneNumberVerifyNewPhoneNumber
                  ? ''
                  : me?.phoneNumber ?? '',
              readOnly: reason.readOnly,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                child: AppText(t.sms.cannotReceive, color: AppColors.blue),
                onPressed: () {
                  showAppSheet(context, builder: (_) => const ContactUsSheet());
                },
              ),
            ),
            const SizedBox(height: 36),
            ActionButton(
              text: t.common.next,
              onPressed: () async {
                if (reason == .changePhoneNumberVerifyNewPhoneNumber) {
                  final passed = await _checkNewPhoneNumber(
                    ref,
                    countryCode,
                    phoneNumber,
                  );
                  if (!passed) return;
                  if (!context.mounted) return;
                }
                final canNext = await startSMSVerify(
                  context,
                  telNo: phoneNumber,
                  telCode: countryCode,
                );
                if (canNext != true) return;
                if (!context.mounted) return;
                final verificationCode = await showVerificationCodePage(
                  context,
                  title: switch(reason) {
                    .changePinCodeVerifyPhoneNumber => t.verificationCode.changePassword,
                    .bakongPinVerifyPhoneNumber => t.verificationCode.bakongPinModify,
                    _ => t.verificationCode.changePhoneNumber,
                  },
                  telCode: countryCode,
                  telNo: phoneNumber,
                  syncCallAfterVerified: switch(reason) {
                    .changePinCodeVerifyPhoneNumber => (_) async => true,
                    // .bakongPinVerifyPhoneNumber => (code) => ref.read(apiBakongLinkAccountModifyPinVerifiyCodeProvider(code: code).future),
                    _ => null,
                  },
                );
                if (verificationCode == null) return;
                if (!context.mounted) return;
                switch (reason) {
                  case .changePhoneNumberVerifyOldPhoneNumber:
                    // changePhoneNumber step 2: verify new phone number
                    context.pushNamed(
                      AppRoute.verifyPhoneNumber.name,
                      extra: VerifyPhoneNumberReason.changePhoneNumberVerifyNewPhoneNumber,
                    );
                  case .changePhoneNumberVerifyNewPhoneNumber:
                    // changePhoneNumber step 3: verify PIN code
                    final pinCode = await showPinCodeVerify(ref);
                    if (pinCode == null) return;
                    final succeeded = await _updatePhoneNumber(
                      ref,
                      countryCode,
                      phoneNumber,
                    );
                    if (!succeeded) return;
                    final confirmed = await showAppDialog(
                      dissmissible: false,
                      closable: false,
                      isFilledButton: false,
                      titleText: t.common.tips,
                      contentText: t.phone.changeSucceeded,
                    );
                    if (confirmed ?? false) {
                      ref.read(utilsProvider.notifier).logout();
                    }
                  case .changePinCodeVerifyPhoneNumber:
                    // changePinCode step 2: set pin code
                    final succeeded = await showPinCodeSetting(
                      context,
                      oldPinCode: oldPinCode,
                      verificationCode: verificationCode,
                    );
                    if (!context.mounted) return;
                    if (succeeded ?? false) {
                      showToast(t.common.xxxSucceeded(xxx: t.pin.change));
                      context.goNamed(AppRoute.home.name);
                    }
                  case .bakongPinVerifyPhoneNumber:
                    if (!context.mounted) return;
                    context.pushNamed(AppRoute.bakongPinModify.name);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _checkNewPhoneNumber(
    WidgetRef ref,
    String countryCode,
    String phoneNumber,
  ) async {
    try {
      showLoading();
      await ref.read(
        apiCheckPhoneNumberProvider(
          countryCode: countryCode,
          phoneNumber: phoneNumber,
        ).future,
      );
      return true;
    } catch (e) {
      showErrorToast(e);
      return false;
    } finally {
      hideLoading();
    }
  }

  Future<bool> _updatePhoneNumber(
    WidgetRef ref,
    String countryCode,
    String phoneNumber,
  ) async {
    try {
      showLoading();
      await ref.read(
        apiUpdateMyPhoneNumberProvider(
          countryCode: countryCode,
          phoneNumber: phoneNumber,
        ).future,
      );
      ref.read(meProvider.notifier).reload();
      return true;
    } catch (e) {
      showErrorToast(e);
      return false;
    } finally {
      hideLoading();
    }
  }
}
