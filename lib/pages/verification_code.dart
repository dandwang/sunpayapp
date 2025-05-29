import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/common/extensions/duration.dart';
import 'package:sunpay/common/providers/countdown.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/pages/pin_code_verify.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/cupertino_keyboard.dart';
import 'package:sunpay/widgets/views.dart';

mixin _Providers {
  InputProvider get codeProvider => inputProvider(InputFamilies.verificationCode);
}

/// 验证码页面
/// 
/// [routeChain] 路由链, 验证成功后读取第一个路由进行跳转, 跳转时会继续将剩余
/// 的路由传入下一个页面
/// 
/// 验证码页面验证成功后会将[phoneNumber]和[code]合并传给extra字段,
/// ```
/// extra: {
///   'routeChain': routeChain
///   'telCode': telCode,
///   'telNumber': telNumber,
///   'code': verificationCode
/// }
/// ```
class VerificationCodePage extends StatelessWidget {
  const VerificationCodePage({ 
    super.key,
    required this.telCode,
    required this.telNumber,
    required this.routeChain
  });
  final String telCode;
  final String telNumber;
  final List<AppRoute> routeChain;

  @override
  Widget build(BuildContext context) {

    final contentView = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        children: [
          const SizedBox(height: 40),
          _VerificationCodeText(telCode: telCode, telNumber: telNumber,),
          const SizedBox(height: 30),
          _Inputs(telCode: telCode, telNumber: telNumber, routeChain: routeChain,),
          const SizedBox(height: 5),
          _Coundown(telCode: telCode, telNumber: telNumber,),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: contentView,),
            _Keyboard(),
          ],
        ),
      ),
    );
  }
}

class _VerificationCodeText extends _ConsumerWidget {
  const _VerificationCodeText({
    required super.telCode,
    required super.telNumber
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    /// 显示前2后4
    final phoneNumber = '$telCode$telNumber';
    var hideCount = phoneNumber.substring(2, phoneNumber.length - 4).length;
    final safeNumber = phoneNumber.replaceRange(2, phoneNumber.length - 4, '*' * hideCount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(width: double.infinity,),
        TitleTile(t.verificationCode.self),
        const SizedBox(height: 10,),
        Text(
          t.verificationCode.hintText(number: safeNumber), 
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.grey8F
          ),
        ),
      ],
    );
  }
}

class _Inputs extends _ConsumerWidget {
  const _Inputs({
    required super.telCode,
    required super.telNumber,
    required this.routeChain,
  });
  final List<AppRoute> routeChain;

  onVerify(WidgetRef ref) async {
    final code = ref.read(codeProvider);
    await Future.delayed(const Duration(seconds: 3),);
    var nextRoute = routeChain.removeAt(0);
    if (nextRoute == AppRoute.pinCodeVerify) {
      final verified = await showPinCodeVerify(
        ref.context, 
        telCode: telCode, 
        telNumber: telNumber,
      );
      if (verified == null || routeChain.isEmpty) {
        ref.context.pop();
        return;
      }
      nextRoute = routeChain.removeAt(0);
    }
    ref.context.pushReplacementNamed(
      nextRoute.name, 
      extra: {
        'telCode': telCode,
        'telNumber': telNumber,
        'code': code,
        'routeChain': routeChain
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(codeProvider, (_, text) {
      if (text.length == 6) {
        onVerify(ref);
      }
    });
    final text = ref.watch(codeProvider);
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
              error: false,
            ),
          );
        }),
      ),
    );
  }
}

class _Coundown extends _ConsumerWidget {
  const _Coundown({ required super.telCode, required super.telNumber});

  onResend(WidgetRef ref) async {
    ref.read(countdownProvider.notifier).start(const Duration(seconds: 10));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final duration = ref.watch(countdownProvider);
    final child = switch (duration) {
      null => CupertinoButton(
        sizeStyle: CupertinoButtonSize.small,
        padding: EdgeInsets.zero,
        child: Text(
          t.verificationCode.resend, 
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF0075FC),
          ),
        ), 
        onPressed: () => onResend(ref),
      ),
      _ => Text(
        t.verificationCode.countDown(seconds: duration.inRoundedSeconds),
        style: const TextStyle(
          fontSize: 14,
          color: AppColors.grey8F,
        ),
      ),
    };
    return Row(
      children: [
        const SizedBox(width: 11,),
        child
      ],
    );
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
        final text = ref.read(codeProvider);
        if (text.isEmpty) {
          return;
        }
        ref.read(codeProvider.notifier).set(text.substring(0, text.length - 1));
      }
    );
  }
}

class _InputTile extends StatelessWidget {
  const _InputTile({ 
    this.char, 
    this.hasFocus = false,
    this.error = false
  });
  final String? char;
  final bool hasFocus;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: hasFocus ? AppColors.primary.withValues(alpha: 0.1) : AppColors.greyF6,
          borderRadius: BorderRadius.circular(6),
          border: error
            ? Border.all(color: const Color(0xFFD70000))
            : (hasFocus ? Border.all(color: AppColors.primary) : null),
        ),
        child: char != null
          ? Center(child: Text(char!, style: const TextStyle(fontSize: 22),),)
          : null,
      ),
    );
  }
}

abstract class _ConsumerWidget extends ConsumerWidget with _Providers {
  const _ConsumerWidget({
    required this.telCode,
    required this.telNumber,
  });
  final String telCode;
  final String telNumber;
}