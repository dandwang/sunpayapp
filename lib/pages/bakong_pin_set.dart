import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';


import '../i18n/strings.g.dart';
import '../providers/inputs.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/routes.dart';
import '../widgets/cupertino_keyboard.dart';

enum BakongPinSetType {
  set,
  modify,
}

class BakongPinSetPage extends ConsumerStatefulWidget {
  final BakongPinSetType type;

  const BakongPinSetPage({
    super.key,
    this.type = .set
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _BakongPinSetPageState();
}

class _BakongPinSetPageState extends ConsumerState<BakongPinSetPage> {
  final codeProvider = textInputProvider(.bakongPinCodeSet);
  final loadingProvider = boolValueProvider(.bakongPinCodeSet);

  bool showKeyboard = false;

  @override
  Widget build(BuildContext context) {
    final text = ref.watch(codeProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(t.bakongPinBind.title),
      ),
      backgroundColor: Colors.white,
      body: GestureDetector(
        behavior: .translucent,
        onTap: () {
          setState(() {
            showKeyboard = false;
          });
        },
        child: SafeArea(
          bottom: false,
          child: Column(
            spacing: 30,
            children: [
              // if (widget.force) const SizedBox(height: kToolbarHeight),
              const SizedBox(height: 52.97),
              Text(t.bakongPinBind.subtitle, style: const .new(fontSize: 27.51, fontWeight: .w500)),
              Text(t.bakongPinBind.tip, style: const .new(fontSize: 14, color: AppColors.grey8F)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: GestureDetector(
                  // behavior: .translucent,
                  onTap: () {
                    setState(() {
                      showKeyboard = true;
                    });
                  },
                  child: Row(
                    spacing: 10,
                    children: List.generate(6, (index) {
                      return Expanded(
                        child: _InputTile(
                          char: text.isEmpty ? null : (index < text.length ? '*' : null),
                          hasFocus: text.length == index,
                        ),
                      );
                    }),
                  ),
                ),
              ),
              FractionallySizedBox(
                widthFactor: 0.5,
                child: Padding(
                  padding: const .only(top: 66),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      padding: const .symmetric(horizontal: 66, vertical: 13),
                      backgroundColor: text.length < 6 ? AppColors.greyC5 : null,
                    ),
                    onPressed: () {
                      if (text.length != 6) return;

                      context.pushNamed(switch (widget.type) {
                        .set => AppRoute.bakongPinConfirm.name,
                        .modify => AppRoute.bakongPinModifyConfirm.name,
                      });
                    },
                    child: Text(t.common.next),
                  ),
                ),
              ),
              // CupertinoNumberKeyboard2( // 大键盘
              //   random: true,
              //   onInput: (char) {
              //     final text = ref.read(codeProvider);
              //     if (text.length == 6) {
              //       return;
              //     }
              //     ref.read(codeProvider.notifier).set(text + char);
              //   },
              //   onBackspace: () {
              //     final text = ref.read(codeProvider);
              //     if (text.isEmpty) {
              //       return;
              //     }
              //     ref.read(codeProvider.notifier).set(text.substring(0, text.length - 1));
              //   },
              // ),
              const Spacer(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                switchInCurve: Curves.easeInCubic,
                switchOutCurve: Curves.easeInQuart,
                transitionBuilder: (child, animation) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 1), // 从底部
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  );
                },
                child: showKeyboard
                  ? GestureDetector(
                      behavior: .opaque,
                      onTap: (){},
                      child: CupertinoNumberKeyboard( // 小键盘
                        random: true,
                        onInput: (char) {
                          if (text.length == 6) {
                            return;
                          }
                    
                          if (ref.read(loadingProvider)) {
                            return;
                          }
                    
                          ref.read(codeProvider.notifier).set(text + char);
                        },
                        onBackspace: () {
                          if (ref.read(loadingProvider)) {
                            return;
                          }
                    
                          if (text.isEmpty) {
                            return;
                          }
                          ref.read(codeProvider.notifier).set(text.substring(0, text.length - 1));
                        },
                      ),
                  ) : Container(
                    margin: const .symmetric(horizontal: 15, vertical: 24),
                    padding: const .symmetric(horizontal: 16, vertical: 18),
                    decoration: BoxDecoration(
                      borderRadius: .circular(8),
                      color: AppColors.orange98.withAlpha(23),
                    ),
                    child: Column(
                      mainAxisSize: .min,
                      crossAxisAlignment: .start,
                      children: [
                        Text(t.bakongPinBind.tips.title, style: const .new(color: AppColors.orange28, fontSize: 14, fontWeight: .bold)),
                        const SizedBox(height: 20),
                        Text(t.bakongPinBind.tips.one, style: const .new(color: AppColors.orange28, fontSize: 14, fontWeight: .w400)),
                        Text(t.bakongPinBind.tips.two, style: const .new(color: AppColors.orange28, fontSize: 14, fontWeight: .w400)),
                      ],
                    ),
                  ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputTile extends StatelessWidget {
  const _InputTile({this.char, this.hasFocus = false});
  final String? char;
  final bool hasFocus;

  @override
  Widget build(BuildContext context) {
    final bgColor = switch (hasFocus) {
      true => AppColors.primary.withValues(alpha: 0.1),
      _ => AppColors.greyF6,
    };
    final borderColor = switch (hasFocus) {
      true => AppColors.primary,
      _ => Colors.transparent,
    };
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: .circular(6),
          border: .all(color: borderColor),
        ),
        child: char != null
            ? Center(child: Text(char!, style: const .new(fontSize: 22)))
            : null,
      ),
    );
  }
}
