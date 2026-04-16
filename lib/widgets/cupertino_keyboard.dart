import 'dart:math';

import 'package:flutter/material.dart';

import '../utils/colors.dart';
import '../extensions/text_style.dart';


/// 苹果数字键盘-长方形按钮
class CupertinoNumberKeyboard extends StatefulWidget {
  const CupertinoNumberKeyboard({
    super.key,
    this.random = false,
    required this.onInput,
    required this.onBackspace
  });
  final bool random;
  final ValueChanged<String> onInput;
  final VoidCallback onBackspace;

  @override
  createState() => _CupertinoNumberKeyboard();
}

class _CupertinoNumberKeyboard extends State<CupertinoNumberKeyboard> {
  final itemHeight = 46.0;
  final items = List.generate(10, (index) => '${index == 9 ? 0 : index + 1}');

  @override
  void initState() {
    super.initState();

    if (widget.random) {
      items.shuffle();
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemWidth = (MediaQuery.of(context).size.width - 24) / 3;
    final size = Size(itemWidth, itemHeight);

    final newItems = items.map((item) => _KeyButton(
      size: size,
      label: item,
      onPressed: () => widget.onInput(item))
    ).toList();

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
          ...newItems.sublist(0, 9),
          SizedBox(width: size.width, height: size.height,),
          newItems.last,
          _BackspaceButton(size: size, onPressed: widget.onBackspace,)
        ],
      ),
    );
  }
}

/// 苹果数字键盘-圆形按钮
class CupertinoNumberKeyboard2 extends StatefulWidget {
  const CupertinoNumberKeyboard2({
    super.key,
    this.maxHeight = 370,
    this.padding = const EdgeInsets.symmetric(horizontal: 44, vertical: 20),
    this.showDot = false,
    this.random = false,
    required this.onInput,
    required this.onBackspace
  });
  final double maxHeight;
  final EdgeInsets padding;
  final bool showDot;
  final bool random;
  final ValueChanged<String> onInput;
  final VoidCallback onBackspace;

  @override
  State<StatefulWidget> createState() => _CupertinoNumberKeyboard2();
}

class _CupertinoNumberKeyboard2 extends State<CupertinoNumberKeyboard2> {
  final items = List.generate(10, (index) => '${index == 9 ? 0 : index + 1}');

  @override
  void initState() {
    super.initState();
    if (widget.random) {
      items.shuffle();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (_, c) {
      final keyButtons = items.map((item) => _KeyButton2(label: item, onPressed: () => widget.onInput(item))).toList();
      
      return Container(
        padding: widget.padding,
        constraints: BoxConstraints(
          minHeight: 0,
          maxHeight: min(widget.maxHeight, c.maxHeight)
        ),
        child: Column(
          spacing: 20,
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: keyButtons.sublist(0, 3),
              )
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: keyButtons.sublist(3, 6),
              )
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: keyButtons.sublist(6, 9),
              )
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (widget.showDot)
                    _KeyButton2(label: '.', onPressed: () => widget.onInput('.'),)
                  else
                    const _KeyButton2(),
                  keyButtons.last,
                  _KeyButton2(isBackspace: true, onPressed: () => widget.onBackspace()),
                ],
              )
            ),
          ],
        ),
      );
    });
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
    const fontSize = 25.0;
    final fontHeight = estimateFontHeight(context, fontSize);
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
            child: Text(label, style: TextStyle(fontSize: fontSize, height: fontHeight),),
          ),
        );
      },
      onTap: onPressed,
    );
  }
}

class _KeyButton2 extends StatelessWidget {
  const _KeyButton2({
    this.label,
    this.isBackspace = false,
    this.onPressed
  });
  final String? label;
  final bool isBackspace;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    const fontSize = 25.0;
    final fontHeight = estimateFontHeight(context, fontSize);
    return _TapFeedback(
      builder: (tapDown) {
        final child = switch (isBackspace) {
          true => Icon(
            tapDown ? Icons.backspace : Icons.backspace_outlined,
            color: Colors.black,
          ),
          _ => switch (label) {
            null => null,
            _ => Text(label!, style: TextStyle(fontSize: 25, height: fontHeight)),
          },
        };
        return AspectRatio(
          aspectRatio: 1,
          child: child != null 
            ? LayoutBuilder(builder: (_, c) {
              return Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: tapDown ? AppColors.greyBB : AppColors.background2,
                  borderRadius: BorderRadius.circular(c.maxHeight / 2),
                ),
                child: Center(child: child,),
              );
            })
            : null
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
              tapDown ? Icons.backspace : Icons.backspace_outlined,
              color: Colors.black,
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