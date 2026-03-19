import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/inputs.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../widgets/cupertino_keyboard.dart';

enum BakongPinConfirmType {
  set,
  modify,
}

class BakongPinConfirmPage extends ConsumerStatefulWidget {
  final BakongPinConfirmType type;

  const BakongPinConfirmPage({
    super.key,
    this.type = .set,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _BakongPinConfirmPageState();
}

class _BakongPinConfirmPageState extends ConsumerState<BakongPinConfirmPage> {
  final codeProvider = textInputProvider(TextInputClan.bakongPinCodeSet);
  final loadingProvider = boolValueProvider(BoolValueClan.bakongPinCodeSet);

  bool showKeyboard = false;
  bool hasError = false;
  String pinCode = '';

  @override
  Widget build(BuildContext context) {
    final text = ref.watch(codeProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(t.bakongPinConfirm.title),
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
            spacing: 26,
            children: [
              const SizedBox(height: 40),
              Text(t.bakongPinConfirm.subtitle, style: const .new(fontSize: 27.51, fontWeight: .w500)),
              Text(t.bakongPinConfirm.tip, style: const .new(fontSize: 14, color: AppColors.grey8F)),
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
                          char: pinCode.isEmpty ? null : (index < pinCode.length ? '*' : null),
                          hasFocus: pinCode.length == index,
                          hasError: hasError,
                        ),
                      );
                    }),
                  ),
                ),
              ),
              FractionallySizedBox(
                widthFactor: 0.5,
                child: Padding(
                  padding: const .only(top: 20),
                  child: Column(
                    mainAxisSize: .min,
                    spacing: 18,
                    children: [
                      Text(hasError ? t.bakongPinConfirm.error : '', style: const .new(color: AppColors.red, fontSize: 14),),
                      FractionallySizedBox(
                        widthFactor: 1,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            padding: const .symmetric(horizontal: 0, vertical: 13),
                            backgroundColor: pinCode.length < 6 ? AppColors.greyC5 : null,
                          ),
                          onPressed: () async {
                            if (pinCode.length != 6) return;
                        
                            if (pinCode != text) {
                              setState(() {
                                hasError = true;
                              });
                        
                              return;
                            }
                        
                            try {
                              showLoading();
                              ref.read(loadingProvider.notifier).set(true);
                              await ref.read(switch(widget.type) {
                                .set => apiBakongLinkAccountAddPinProvider(pin: text).future,
                                .modify => apiBakongLinkAccountmodifyPinProvider(pin: text).future
                              });
                              if (!ref.context.mounted) return;
                              // ignore: unused_result
                              ref.refresh(apiBakongLinkAccountInfoProvider);
                              context.goNamed(AppRoute.me.name);
                            } catch (e) {
                              showErrorToast(e);
                              // ref.read(codeProvider.notifier).set('');
                            } finally {
                              hideLoading();
                              ref.read(loadingProvider.notifier).set(false);
                            }
                            
                          },
                          child: Text(t.common.ok),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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
                          if (pinCode.length == 6) {
                            return;
                          }
                    
                          if (ref.read(loadingProvider)) {
                            return;
                          }
                    
                          setState(() {
                            pinCode += char;
                          });
                        },
                        onBackspace: () {
                          if (ref.read(loadingProvider)) {
                            return;
                          }
                    
                          if (text.isEmpty) {
                            return;
                          }
                    
                          setState(() {
                            hasError = false;
                            pinCode = pinCode.substring(0, pinCode.length - 1);
                          });
                        },
                      ),
                  ) : Container(
                      margin: .symmetric(horizontal: 15, vertical: max(MediaQuery.of(context).padding.bottom, 24)),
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
  const _InputTile({this.char, this.hasFocus = false, this.hasError = false});
  final String? char;
  final bool hasFocus;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final bgColor = switch (hasFocus) {
      true => AppColors.primary.withValues(alpha: 0.1),
      _ => AppColors.greyF6,
    };
    final borderColor = switch(hasError) {
      true => AppColors.red,
      _ => switch (hasFocus) {
        true => AppColors.primary,
        _ => Colors.transparent,
      }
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
