import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quiver/async.dart';

import '../common/extensions/duration.dart';
import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/inputs.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../widgets/cupertino_keyboard.dart';
import '../widgets/sms_verify.dart';
import '../widgets/views.dart';
import '../extensions/text_style.dart';

mixin _Providers {
  TextInputProvider get codeProvider =>
      textInputProvider(TextInputClan.verificationCode);
  BoolValueProvider get loadingProvider =>
      boolValueProvider(BoolValueClan.setNameLoading);
}

/// 验证码页面
///
/// [telCode] 区号
///
/// [telNo]   手机号
///
/// 验证码验证成功后退出并返回当前验证码, 失败后停留页面不返回
Future<String?> showVerificationCodePage(
  BuildContext context, {
  required String title,
  required String telCode,
  required String telNo,
  Future<bool> Function(String)? syncCallAfterVerified,
  bool isMaterial = false,
}) async {
  return context.pushNamed(
    AppRoute.verificationCode.name,
    queryParameters: {
      AppRouteQueryParameter.title.name: title,
      AppRouteQueryParameter.countryCode.name: telCode,
      AppRouteQueryParameter.phoneNumber.name: telNo,
    },
    extra: syncCallAfterVerified,
  );
}

class VerificationCodePage extends StatelessWidget {
  const VerificationCodePage({
    super.key,
    required this.title,
    required this.telCode,
    required this.telNo,
    this.syncCallAfterVerified,
  });
  final String title;
  final String telCode;
  final String telNo;
  final Future<bool> Function(String)? syncCallAfterVerified;

  @override
  Widget build(BuildContext context) {
    final contentView = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        children: [
          const SizedBox(height: 40),
          _VerificationCodeText(telCode: telCode, telNo: telNo),
          const SizedBox(height: 30),
          _Inputs(
            telCode: telCode,
            telNo: telNo,
            syncCallAfterVerified: syncCallAfterVerified,
          ),
          const SizedBox(height: 5),
          _Coundown(telCode: telCode, telNo: telNo),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(title), backgroundColor: Colors.white),
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(child: contentView),
            _Keyboard(),
          ],
        ),
      ),
    );
  }
}

class _VerificationCodeText extends _ConsumerWidget {
  const _VerificationCodeText({required super.telCode, required super.telNo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    /// 显示前2后4
    final phoneNumber = '$telCode$telNo';
    var hideCount = phoneNumber.substring(2, phoneNumber.length - 4).length;
    final safeNumber = phoneNumber.replaceRange(
      2,
      phoneNumber.length - 4,
      '*' * hideCount,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(width: double.infinity),
        TitleTile(t.verificationCode.self),
        const SizedBox(height: 10),
        Text(
          t.verificationCode.hintText(number: safeNumber),
          style: const TextStyle(fontSize: 14, color: AppColors.grey8F),
        ),
      ],
    );
  }
}

class _Inputs extends _ConsumerWidget {
  const _Inputs({
    required super.telCode,
    required super.telNo,
    this.syncCallAfterVerified,
  });
  final Future<bool> Function(String)? syncCallAfterVerified;

  Future<void> onVerify(WidgetRef ref) async {
    final code = ref.read(codeProvider);
    final data = {'mobileArea': telCode, 'mobileNo': telNo, 'verifyCode': code};
    try {
      showLoading();
      ref.read(loadingProvider.notifier).set(true);
      if (syncCallAfterVerified != null) {
        final succeed = await syncCallAfterVerified?.call(code);
        if (succeed != true) {
          ref.read(loadingProvider.notifier).set(false);
          return;
        }
      } else {
        await ref.read(apiVerifySmsCodeProvider(data).future);
      }
      if (!ref.context.mounted) return;
      Navigator.of(ref.context).pop(code);
    } catch (e) {
      showErrorToast(e);
      ref.read(codeProvider.notifier).set('');
    } finally {
      hideLoading();
      ref.read(loadingProvider.notifier).set(false);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(codeProvider, (_, text) {
      if (text.length == 6) {
        onVerify(ref);
      }
    });
    final text = ref.watch(codeProvider);
    // final loading = ref.watch(loadingProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11),
      child: Row(
        spacing: 10,
        children: List.generate(6, (index) {
          return Expanded(
            child: _InputTile(
              char: text.isEmpty
                  ? null
                  : (index < text.length ? text[index] : null),
              hasFocus: text.length == index,
              loading: false,
            ),
          );
        }),
      ),
    );
  }
}

class _Coundown extends ConsumerStatefulWidget {
  const _Coundown({required this.telCode, required this.telNo});
  final String telCode;
  final String telNo;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CoundownState();
}

class _CoundownState extends ConsumerState<_Coundown> {
  late CountdownTimer countdownTimer;

  @override
  initState() {
    super.initState();
    startCountDown();
  }

  void startCountDown() {
    countdownTimer =
        CountdownTimer(const Duration(seconds: 60), const Duration(seconds: 1))
          ..listen((_) {
            if (mounted) {
              setState(() {});
            }
          });
  }

  Future<void> onResend(WidgetRef ref) async {
    final verified = await startSMSVerify(
      context,
      telNo: widget.telNo,
      telCode: widget.telCode,
    );
    if (verified == true) {
      startCountDown();
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = switch (countdownTimer.isRunning) {
      true => Text(
        t.verificationCode.countDown(
          seconds: countdownTimer.remaining.inRoundedSeconds,
        ),
        style: const TextStyle(fontSize: 14, color: AppColors.grey8F),
      ),
      _ => CupertinoButton(
        sizeStyle: CupertinoButtonSize.small,
        padding: EdgeInsets.zero,
        child: Text(
          t.verificationCode.resend,
          style: const TextStyle(fontSize: 14, color: Color(0xFF0075FC)),
        ),
        onPressed: () => onResend(ref),
      ),
    };
    return Row(children: [const SizedBox(width: 11), child]);
  }

  @override
  void dispose() {
    countdownTimer.cancel();
    super.dispose();
  }
}

class _Keyboard extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CupertinoNumberKeyboard(
      onInput: (char) {
        final text = ref.read(codeProvider);
        if (text.length == 6) {
          return;
        }
        ref.read(codeProvider.notifier).set(text + char);
      },
      onBackspace: () {
        if (ref.read(loadingProvider)) {
          return;
        }
        final text = ref.read(codeProvider);
        if (text.isEmpty) {
          return;
        }
        ref.read(codeProvider.notifier).set(text.substring(0, text.length - 1));
      },
    );
  }
}

class _InputTile extends StatelessWidget {
  const _InputTile({this.char, this.hasFocus = false, this.loading = false});
  final String? char;
  final bool hasFocus;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    const fontSize = 22.0;
    final fontHeight = estimateFontHeight(context, fontSize);
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: loading
              ? AppColors.greyBB
              : (hasFocus
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : AppColors.greyF6),
          borderRadius: BorderRadius.circular(6),
        ),
        child: char != null
            ? Center(child: Text(char!, style: TextStyle(fontSize: fontSize, height: fontHeight)))
            : null,
      ),
    );
  }
}

abstract class _ConsumerWidget extends ConsumerWidget with _Providers {
  const _ConsumerWidget({required this.telCode, required this.telNo});
  final String telCode;
  final String telNo;
}
