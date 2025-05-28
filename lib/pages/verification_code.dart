import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/common/extensions/duration.dart';
import 'package:sunpay/common/providers/countdown.dart';
import 'package:sunpay/i18n/strings.g.dart';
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
/// extra: {
///   'routeChain': routeChain
///   'phoneNumber': phoneNumber,
///   'code': verificationCode
/// }
class VerificationCodePage extends StatelessWidget {
  const VerificationCodePage({ 
    super.key,
    required this.phoneNumber,
    required this.routeChain
  });
  final String phoneNumber;
  final List<AppRoute> routeChain;

  @override
  Widget build(BuildContext context) {

    final contentView = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        children: [
          const SizedBox(height: 40),
          _VerificationCodeText(phoneNumber: phoneNumber),
          const SizedBox(height: 30),
          _Inputs(phoneNumber: phoneNumber, routeChain: routeChain,),
          const SizedBox(height: 5),
          _Coundown(phoneNumber: phoneNumber),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(),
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

class _VerificationCodeText extends ConsumerWidget {
  const _VerificationCodeText({
    required this.phoneNumber
  });
  final String phoneNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    /// 显示前2后4
    var hideCount = phoneNumber.substring(2, phoneNumber.length - 4).length;
    final safeNumber = phoneNumber.replaceRange(2, phoneNumber.length - 4, '*' * hideCount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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

class _Inputs extends ConsumerWidget with _Providers {
  const _Inputs({
    required this.phoneNumber,
    required this.routeChain
  });
  final String phoneNumber;
  final List<AppRoute> routeChain;

  onVerify(WidgetRef ref) async {
    final code = ref.read(codeProvider);
    await Future.delayed(const Duration(seconds: 3),);
    final nextRoute = routeChain.removeAt(0);
    ref.context.goNamed(
      nextRoute.name, 
      extra: {
        'phoneNumber': phoneNumber,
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

class _Coundown extends ConsumerWidget {
  const _Coundown({ required this.phoneNumber });
  final String phoneNumber;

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