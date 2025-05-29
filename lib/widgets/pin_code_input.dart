import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/widgets/cupertino_keyboard.dart';

/// PIN 码输入框与键盘
/// 
/// ```
/// +--------------------------------+
/// |             6-Boxs             |
/// +--------------------------------+
/// |            Keyboard            |
/// +--------------------------------+
/// ```
/// 
/// [threshold] 触发[onSubmitted]的阈值, 默认6个字符
/// 
/// [locked] 表示输入框锁定, 整个输入框显示红色
/// 
/// [onSubmitted] 当输入的字符
/// 
/// notes: 可以使用Provider来操作
/// 
/// ```
/// final codeProvider = inputProvider(InputFamilies.pinCode);
/// ```
class PinCodeInput extends StatelessWidget {
  const PinCodeInput({
    super.key,
    this.threshold = 6,
    this.locked = false,
    required this.onSubmitted
  });
  final int threshold;
  final bool locked;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Inputs(
          count: threshold, 
          locked: locked,
          onSubmitted: onSubmitted,
        ),
        const SizedBox(height: 40,),
        Flexible(child: _Keyboard(locked: locked,),),
      ],
    );
  }
}

class _Inputs extends ConsumerWidget {
  const _Inputs({ 
    required this.count,
    required this.locked,
    required this.onSubmitted
  });
  final int count;
  final bool locked;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final codeProvider = inputProvider(InputFamilies.pinCode);
    ref.listen(codeProvider, (_, code) {
      if (code.length == count) {
        onSubmitted(code);
      }
    });
    final text = ref.watch(codeProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Row(
        spacing: 10,
        children: List.generate(count, (index) {
          return Expanded(
            child: _InputTile(
              char: text.isEmpty 
                ? null
                : (index < text.length ? '*' : null),
              hasFocus: text.length == index,
              locked: locked,
            ),
          );
        }),
      ),
    );
  }
}

class _Keyboard extends ConsumerWidget {
  const _Keyboard({ required this.locked });
  final bool locked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final codeProvider = inputProvider(InputFamilies.pinCode);
    return CupertinoNumberKeyboard2(
      onInput: (char) {
        if (locked) {
          return;
        }
        final text = ref.read(codeProvider);
        if (text.length == 6) {
          return;
        }
        ref.read(codeProvider.notifier).set(text + char);
      }, 
      onBackspace: () {
        if (locked) {
          return;
        }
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
    this.locked = false
  });
  final String? char;
  final bool hasFocus;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final bgColor = switch (locked) {
      true => AppColors.greyC5,
      _ => switch(hasFocus) {
        true => AppColors.primary.withValues(alpha: 0.1),
        _ => AppColors.greyF6
      }
    };
    final borderColor = switch (locked) {
      true => const Color(0xFFD70000),
      _ => switch(hasFocus) {
        true => AppColors.primary,
        _ => null
      }
    };
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(6),
          border: borderColor != null 
            ? Border.all(color: borderColor)
            : null,
        ),
        child: char != null
          ? Center(child: Text(char!, style: const TextStyle(fontSize: 22),),)
          : null,
      ),
    );
  }
}