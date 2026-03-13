import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:loading_indicator/loading_indicator.dart';

import '../i18n/strings.g.dart';
import '../models/bakong_link_account_verify_pin_result.dart';
import '../pages/customer_service.dart';
import '../providers/apis.dart';
import '../providers/inputs.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/globals.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../widgets/pin_code_input.dart';
import 'verify_phone_number.dart';

mixin _Providers {
  ObjectValueProvider<BakongLinkAccountVerifyPinResult> get resultProvider => objectValueProvider(.bakongLinkAccountVerifyPinResult);
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueClan.bakongPinCodeVerifying);
}

class BakongPinVerifyPage extends ConsumerStatefulWidget {

  const BakongPinVerifyPage({
    super.key,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _BakongPinVerifyState();
}

class _BakongPinVerifyState extends ConsumerState<BakongPinVerifyPage> {
  @override
  Widget build(BuildContext context) {
    ref.listen(objectValueProvider(.bakongLinkAccountVerifyPinResult), (_, _) {});
    ref.listen(stringValueProvider(.bakongPinVerifyPhoneNumber), (_, _) {});
    ref.listen(textInputProvider(.bakongPinVerifyPhoneNumber), (_, _) {});

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(t.bakongPinModify.title)
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            Text(t.bakongPinModify.subtitle, style: const .new(fontSize: 27, fontWeight: .w500)),
            const SizedBox(height: 30),
            Text(t.bakongPinModify.tip, style: const .new(fontSize: 14, color: AppColors.grey8F)),
            const SizedBox(height: 4),
            const _ErrorText(forceVerify: true),
            const SizedBox(height: 10),
            Flexible(
              child: _Inputs(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorText extends ConsumerWidget with _Providers {
  const _ErrorText({required this.forceVerify});
  final bool forceVerify;

  void onContact(WidgetRef ref) async {
    if (forceVerify) {
      showCustomerService(lockScreenPageKey.currentContext!);
    } else {
      showCustomerService(ref.context);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(resultProvider);

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Center(
        child: Text(
          result?.result == false ? t.bakongPinModify.error : '',
          style: const TextStyle(fontSize: 12, color: Colors.red),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _Inputs extends ConsumerWidget with _Providers {
  // _Inputs();

  void onSubmit(WidgetRef ref, {required BuildContext context, required String pinCode}) async {
    ref.read(resultProvider.notifier).set(null);
    ref.read(loadingProvider.notifier).set(true);

    try {
      final provider = apiBakongLinkAccountVerifyPinProvider(
        pin: pinCode,
      );

      final result = await ref.read(provider.future);
      ref.read(resultProvider.notifier).set(result);

      if (result.mobileArea != null) {
        ref.read(stringValueProvider(StringValueClan.bakongPinVerifyPhoneNumber).notifier).set(result.mobileArea!);
      }

      if (result.mobileNo != null) {
        ref.read(textInputProvider(TextInputClan.bakongPinVerifyPhoneNumber).notifier).set(result.mobileNo!);
      }

      if (!result.result) return;
      if (!ref.context.mounted) return;

      // Navigator.of(ref.context, rootNavigator: true).pop(code);
      context.pushNamed(
        AppRoute.verifyPhoneNumber.name,
        queryParameters: {
          AppRouteQueryParameter.password.name: pinCode,
        },
        extra: VerifyPhoneNumberReason.bakongPinVerifyPhoneNumber,
      );
    } catch (e) {
      showErrorToast(e);
    } finally {
      if (ref.context.mounted) {
        ref.read(loadingProvider.notifier).set(false);
        ref.read(textInputProvider(TextInputClan.pinCode).notifier).set('');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(loadingProvider);
    return Stack(
      children: [
        PinCodeInput(
          locked: false,
          forUpdate: true,
          helpText: t.bakongPinModify.helpText,
          onSubmitted: (pinCode) => onSubmit(ref, context: context, pinCode: pinCode),
        ),
        if (loading)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(color: Colors.white),
              child: Column(
                spacing: 20,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/transfer_lanton.png'),
                  const SizedBox(
                    width: 80,
                    height: 60,
                    child: LoadingIndicator(
                      indicatorType: Indicator.ballPulse,
                      colors: [AppColors.primary],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// void _savePinCode(WidgetRef ref, String pinCode) {
//   final prefs = ref.read(sharedPrefsProvider);
//   prefs.setPinCode(pinCode);
//   prefs.setPinCodeLastSeenDate(DateTime.now().toIso8601String());
// }
