import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:loading_indicator/loading_indicator.dart';

import '../extensions/object.dart';
import '../i18n/strings.g.dart';
import '../models/transfer.dart';
import '../pages/customer_service.dart';
import '../providers/apis.dart';
import '../providers/inputs.dart';
import '../providers/shared_preferences.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/globals.dart';
import '../utils/local_auth.dart';
import '../utils/routes.dart';
import '../widgets/pin_code_input.dart';

/// 验证PIN码
///
/// 该页面不做任何多余的事, 仅验证PIN码, 成功返回PIN码, 退出返回null
///
/// [contentView] 用于显示在PIN码输入框顶部的视图
///
/// [telCode] 手机区号
///
/// [telNo] 手机号
///
/// 强制验证不要使用该控件, 查看[LockScreenAuth]
Future<String?> showPinCodeVerify(
  WidgetRef ref, {
  PinCodeContentView? contentView,
  String? telCode,
  String? telNo,
  bool? isViewMode,
  bool forUpdate = false,
}) async {
  if (isViewMode ?? false) {
    final pinCode = _readPinCode(ref);
    if (pinCode != null) return pinCode;
  }
  return ref.context.pushNamed<String>(
    AppRoute.pinCodeVerify.name,
    extra: contentView ?? DefaultPinCodeContentView(forUpdate: forUpdate),
    queryParameters: {
      AppRouteQueryParameter.countryCode.name: telCode,
      AppRouteQueryParameter.phoneNumber.name: telNo,
      AppRouteQueryParameter.forUpdate.name: forUpdate.toString(),
    },
  );
}

abstract class PinCodeContentView extends StatelessWidget {
  const PinCodeContentView({super.key});
}

/// 默认内容视图, 不包括PIN码输入框和键盘
class DefaultPinCodeContentView extends PinCodeContentView {
  final bool forUpdate;

  const DefaultPinCodeContentView({super.key, required this.forUpdate});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Text(
            context.t.pinCodeVerify.title,
            style: const TextStyle(fontSize: 28, color: AppColors.text),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 67),
          child: Text(
            forUpdate
                ? context.t.pinCodeVerify.hintForUpdate
                : context.t.pinCodeVerify.hintText,
            style: const TextStyle(fontSize: 14, color: AppColors.grey8F),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

/// 转账验证PIN码时的内容视图, 不包括PIN码输入框和键盘
class TransferPinCodeContentView extends PinCodeContentView {
  const TransferPinCodeContentView({super.key, required this.data});

  final TransferPreview data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      spacing: 5,
      children: [
        Image.asset('assets/transfer_trans.png'),
        Text(
          t.transfer.hintText,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.text),
        ),
        Text.rich(
          TextSpan(
            text: data.amount,
            style: textTheme.titleLarge?.copyWith(
              color: AppColors.text,
              fontSize: 20,
            ),
            children: [
              TextSpan(
                text: ' ${data.coin}',
                style: textTheme.bodyMedium?.copyWith(color: AppColors.grey8F),
              ),
            ],
          ),
        ),
        if (data.fees != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '${t.transfer.debitAmount}: ${data.payAmount} ${data.coin}',
              style: textTheme.bodySmall?.copyWith(color: AppColors.primary),
            ),
          ),
        Text.rich(
          TextSpan(
            text: 'to ',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.grey8F),
            children: [
              TextSpan(
                text: data.user.name ?? data.user.id,
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.text,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class OtcPinCodeContentView extends PinCodeContentView {
  final String symbol;
  final String amount;
  final String? to;

  const OtcPinCodeContentView({
    super.key,
    required this.symbol,
    required this.amount,
    this.to,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 5,
      children: [
        Image.asset('assets/transfer_trans.png'),
        const SizedBox(height: 4),
        Text(t.transfer.hintText),
        Text.rich(
          TextSpan(
            text: amount,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            children: [
              const WidgetSpan(child: SizedBox(width: 4)),
              TextSpan(
                text: symbol,
                style: const TextStyle(
                  color: AppColors.text2,
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
        if (to != null)
          Text.rich(
            TextSpan(
              text: 'to',
              style: const TextStyle(
                color: AppColors.text2,
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
              children: [
                const WidgetSpan(child: SizedBox(width: 4)),
                TextSpan(
                  text: to,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class BatchTransferContentView extends PinCodeContentView {
  final String symbol;
  final String amount;

  const BatchTransferContentView({
    super.key,
    required this.symbol,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 5,
      children: [
        Image.asset('assets/batch_transfer.png'),
        const SizedBox(height: 4),
        Text(t.batchTransfer.hintText),
        Text.rich(
          TextSpan(
            text: amount,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            children: [
              const WidgetSpan(child: SizedBox(width: 4)),
              TextSpan(
                text: symbol,
                style: const TextStyle(
                  color: AppColors.text2,
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

mixin _Providers {
  TextInputProvider get codeProvider =>
      textInputProvider(TextInputClan.pinCode);

  StringValueProvider get errorProvider =>
      stringValueProvider(StringValueClan.pinCodeError);

  BoolValueProvider get loadingProvider =>
      boolValueProvider(BoolValueClan.pinCodeVerifying);

  BoolValueProvider get lockProvider =>
      boolValueProvider(BoolValueClan.pinCodeLocked);
}

class PinCodeVerifyPage extends ConsumerStatefulWidget {
  final Widget contentView;
  final bool force;
  final VoidCallback? dismissWhenForceVerified;
  final String? telCode;
  final String? telNo;
  final bool? isViewMode;
  final bool forUpdate;

  const PinCodeVerifyPage({
    super.key,
    required this.contentView,
    this.force = false,
    this.dismissWhenForceVerified,
    this.telCode,
    this.telNo,
    this.forUpdate = false,
    this.isViewMode,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _PinCodeVerifyPageState();
}

class _PinCodeVerifyPageState extends ConsumerState<PinCodeVerifyPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.force ? null : AppBar(backgroundColor: Colors.white),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            if (widget.force) const SizedBox(height: kToolbarHeight),
            const SizedBox(height: 30),
            widget.contentView,
            const SizedBox(height: 4),
            _ErrorText(forceVerify: widget.force),
            const SizedBox(height: 10),
            Flexible(
              child: _Inputs(
                telCode: widget.telCode,
                telNo: widget.telNo,
                forUpdate: widget.forUpdate,
                forceVerify: widget.force,
                dismissWhenForceVerified: widget.dismissWhenForceVerified,
              ),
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
    var error = ref.watch(errorProvider);
    if (error.startsWith('[U1703]')) {
      return Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Center(
          child: Text.rich(
            TextSpan(
              text: t.pinCodeVerify.lockedHintText,
              children: [
                TextSpan(
                  text: t.customerService.chat,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () => onContact(ref),
                ),
              ],
            ),
            style: const TextStyle(fontSize: 12, color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Center(
        child: Text(
          error,
          style: const TextStyle(fontSize: 12, color: Colors.red),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _Inputs extends ConsumerWidget with _Providers {
  _Inputs({
    this.telCode,
    this.telNo,
    this.forUpdate = false,
    required this.forceVerify,
    this.dismissWhenForceVerified,
  });

  final String? telCode;
  final String? telNo;
  final bool forUpdate;
  final bool forceVerify;
  final VoidCallback? dismissWhenForceVerified;

  void onSubmit(WidgetRef ref, String code) async {
    ref.read(errorProvider.notifier).set('');
    ref.read(loadingProvider.notifier).set(true);
    try {
      final provider = apiPinCodeVerifyProvider(
        code: code,
        telCode: telCode,
        telNo: telNo,
      );
      await ref.read(provider.future);
      _savePinCode(ref, code);
      if (forceVerify) {
        unlockScreen();
      } else {
        if (!ref.context.mounted) return;
        Navigator.of(ref.context, rootNavigator: true).pop(code);
      }
    } catch (e) {
      if (ref.context.mounted) {
        ref
            .read(errorProvider.notifier)
            .set(e.errorMessage ?? t.error.common.network);
        ref.read(loadingProvider.notifier).set(false);
        ref.read(textInputProvider(TextInputClan.pinCode).notifier).set('');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(loadingProvider);
    final locked = ref.watch(lockProvider);
    return Stack(
      children: [
        PinCodeInput(
          locked: locked,
          forUpdate: forUpdate,
          onSubmitted: (code) => onSubmit(ref, code),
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
                  SizedBox(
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

void _savePinCode(WidgetRef ref, String pinCode) {
  final prefs = ref.read(sharedPrefsProvider);
  prefs.setPinCode(pinCode);
  prefs.setPinCodeLastSeenDate(DateTime.now().toIso8601String());
}

String? _readPinCode(WidgetRef ref) {
  final prefs = ref.read(sharedPrefsProvider);
  final lastSeenDateString = prefs.pinCodeLastSeenDate;
  if (lastSeenDateString == null) return null;
  final lastSeenDate = DateTime.parse(lastSeenDateString);
  final duration = DateTime.now().difference(lastSeenDate);
  if (duration > const Duration(minutes: 5)) {
    return null;
  }
  return prefs.pinCode;
}
