import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/cupertino_keyboard.dart';

mixin _Providers {
  InputProvider get codeProvider => inputProvider(InputFamilies.pinCodeVerify);
}

/// 验证PIN码, 和设置PIN码不一样
/// 
/// 如果传入[nextRoute], 验证成功后跳转该route, 如果未传入, 默认返回
/// 并返回输入的PIN码
/// 
/// [options] 有可能接受上个页面传来的数据, 若包含[routeChain]字段, 则
/// 自动跳转到该路由链, 并将[options]合并[code]传给下一个页面
class PinCodeVerifyPage extends StatelessWidget {
  const PinCodeVerifyPage({ 
    super.key,
    this.options
  });
  final Map? options;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        spacing: 30,
        children: [
          _TitleText(),
          _Inputs(options: options,),
          const Spacer(),
          _Keyboard(),
          const Spacer(),
        ],
      ),
    );
  }
}

class _TitleText extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      spacing: 10,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Text(
            t.pinCoderVerify.title, 
            style: const TextStyle(fontSize: 28, color: AppColors.text,),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 67),
          child: Text(
            t.pinCoderVerify.hintText,
            style: const TextStyle(fontSize: 14, color: AppColors.grey8F,),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _Inputs extends ConsumerWidget with _Providers {
  const _Inputs({
    this.options
  });
  final Map? options;

  onSubmit(WidgetRef ref) async {
    final code = ref.watch(codeProvider);
    final List<AppRoute>? routeChain = options?['routeChain'];
    if (routeChain == null || routeChain.isEmpty) {
      ref.context.pop(code);
      return;
    }
    final route = routeChain.removeAt(0);
    ref.context.goNamed(
      route.name, 
      extra: {
        ...?options,
        'routeChain': routeChain,
        'code': code
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(codeProvider, (_, code) {
      if (code.length == 6) {
        onSubmit(ref);
      }
    });
    final text = ref.watch(codeProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Row(
        spacing: 10,
        children: List.generate(6, (index) {
          return Expanded(
            child: _InputTile(
              char: text.isEmpty 
                ? null
                : (index < text.length ? '*' : null),
              hasFocus: text.length == index,
              error: false,
            ),
          );
        }),
      ),
    );
  }
}

class _Keyboard extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CupertinoNumberKeyboard2(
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