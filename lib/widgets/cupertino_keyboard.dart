import 'package:flutter/material.dart';
import 'package:sunpay/utils/colors.dart';


/// 苹果数字键盘-长方形按钮
class CupertinoNumberKeyboard extends StatelessWidget {
  const CupertinoNumberKeyboard({
    super.key,
    required this.onInput,
    required this.onBackspace
  });
  final ValueChanged<String> onInput;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final itemWidth = (MediaQuery.of(context).size.width - 24) / 3;
    final itemHeight = 46.0;
    final size = Size(itemWidth, itemHeight);

    return Container(
      height: 260,
      width: double.infinity,
      padding: const EdgeInsets.only(left: 6, top: 6, right: 6),
      decoration: const BoxDecoration(
        color: Color(0xFFD1D5DB)
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          _KeyButton(size: size, label: '1', onPressed: () => onInput('1'),),
          _KeyButton(size: size, label: '2', onPressed: () => onInput('2'),),
          _KeyButton(size: size, label: '3', onPressed: () => onInput('3'),),
          _KeyButton(size: size, label: '4', onPressed: () => onInput('4'),),
          _KeyButton(size: size, label: '5', onPressed: () => onInput('5'),),
          _KeyButton(size: size, label: '6', onPressed: () => onInput('6'),),
          _KeyButton(size: size, label: '7', onPressed: () => onInput('7'),),
          _KeyButton(size: size, label: '8', onPressed: () => onInput('8'),),
          _KeyButton(size: size, label: '9', onPressed: () => onInput('9'),),
          SizedBox(width: size.width, height: size.height,),
          _KeyButton(size: size, label: '0', onPressed: () => onInput('0'),),
          _BackspaceButton(size: size, onPressed: onBackspace,)
        ],
      ),
    );
  }
}

/// 苹果数字键盘-圆形按钮
class CupertinoNumberKeyboard2 extends StatelessWidget {
  const CupertinoNumberKeyboard2({
    super.key,
    required this.onInput,
    required this.onBackspace
  });
  final ValueChanged<String> onInput;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final itemWidth = (MediaQuery.of(context).size.width - 148) / 3;
    final size = Size(itemWidth, itemWidth);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 44),
      child: Wrap(
        spacing: 30,
        runSpacing: 20,
        children: [
          _KeyButton2(size: size, label: '1', onPressed: () => onInput('1'),),
          _KeyButton2(size: size, label: '2', onPressed: () => onInput('2'),),
          _KeyButton2(size: size, label: '3', onPressed: () => onInput('3'),),
          _KeyButton2(size: size, label: '4', onPressed: () => onInput('4'),),
          _KeyButton2(size: size, label: '5', onPressed: () => onInput('5'),),
          _KeyButton2(size: size, label: '6', onPressed: () => onInput('6'),),
          _KeyButton2(size: size, label: '7', onPressed: () => onInput('7'),),
          _KeyButton2(size: size, label: '8', onPressed: () => onInput('8'),),
          _KeyButton2(size: size, label: '9', onPressed: () => onInput('9'),),
          SizedBox(width: size.width, height: size.height,),
          _KeyButton2(size: size, label: '0', onPressed: () => onInput('0'),),
          _BackspaceButton(size: size, onPressed: onBackspace,)
        ],
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    required this.size,
    required this.label,
    this.onPressed
  });
  final Size size;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return _TapFeedback(
      builder: (tapDown) {
        return Container(
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(
            color: tapDown ? AppColors.greyBB : Colors.white,
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              const BoxShadow(offset: Offset(0, 1), color: Color(0xFF898A8D))
            ]
          ),
          child: Center(
            child: Text(label, style: const TextStyle(fontSize: 25),),
          ),
        );
      },
      onTap: onPressed,
    );
  }
}

class _KeyButton2 extends StatelessWidget {
  const _KeyButton2({
    required this.size,
    required this.label,
    this.onPressed
  });
  final Size size;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return _TapFeedback(
      builder: (tapDown) {
        return Container(
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(
            color: tapDown ? AppColors.greyBB : AppColors.greyF5,
            borderRadius: BorderRadius.circular(size.height / 2),
          ),
          child: Center(
            child: Text(label, style: const TextStyle(fontSize: 32),),
          ),
        );
      },
      onTap: onPressed,
    );
  }
}

class _BackspaceButton extends StatelessWidget {
  const _BackspaceButton({
    required this.size,
    required this.onPressed
  });
  final Size size;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _TapFeedback(
      builder: (tapDown) {
        return SizedBox(
          width: size.width,
          height: size.height,
          child: Center(
            child: Icon(
              tapDown ? Icons.backspace : Icons.backspace_outlined
            ),
          ),
        );
      },
      onTap: onPressed,
    );
  }
}

class _TapFeedback extends StatefulWidget {
  const _TapFeedback({
    required this.builder,
    required this.onTap
  });
  final Widget Function(bool) builder;
  final VoidCallback? onTap;

  @override
  State<StatefulWidget> createState() => _TapFeedbackState();
}

class _TapFeedbackState extends State<_TapFeedback> {
  bool tapDown = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => tapDown = true),
      onTapUp: (_) {
        setState(() => tapDown = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => tapDown = false),
      child: widget.builder(tapDown),
    );
  }
}