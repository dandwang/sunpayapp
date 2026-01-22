import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../i18n/strings.g.dart';
import '../widgets/buttons.dart';

/// 支付中状态页面
/// 
/// 1. 包含支付中动画
/// 
/// 2. [showBackButtonWhileTimesDone]倒计时后显示返回按钮
/// 
/// 3. [onBackButtonPressed] 点击返回按钮回调, 为空时默认返回首页
class PaymentProcessingPage<T> extends StatefulWidget {
  const PaymentProcessingPage({
    super.key,
    required this.request,
    required this.builder,
    this.showBackButtonWhileTimesDone = 5,
    this.onBackButtonPressed,
  });

  /// 发起支付的异步请求, 其返回值影响导向页面
  final Future<T?> Function() request;

  /// 结果导向视图
  final Widget Function(T?) builder;

  /// 显示返回按钮, 单位: 秒
  final int showBackButtonWhileTimesDone;
  final VoidCallback? onBackButtonPressed;

  @override
  State<StatefulWidget> createState() => _PaymentProcessingPageState<T>();
}

class _PaymentProcessingPageState<T> extends State<PaymentProcessingPage<T>> with TickerProviderStateMixin {
  /// animation
  late AnimationController animator;
  bool animated = false;
  late Animation<double> fadeIn;
  late Animation<double> fadeOut;

  /// data?
  bool completed = false;
  T? data;

  @override
  void initState() {
    super.initState();
    animator = AnimationController(
      vsync: this, 
      duration: const Duration(milliseconds: 350),
    );
    animator.addListener(update);
    animator.addStatusListener((status) {
      setState(() {
        animated = status == AnimationStatus.completed;  
      });
    });
    fadeIn = Tween(begin: 0.3, end: 1.0).animate(animator);
    fadeOut = Tween(begin: 1.0, end: 0.0).animate(animator);
    request();
  }

  void request() async {
    data = await widget.request();
    completed = true;
    animator.forward();
    update();
  }

  void update() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final contentView = Stack(
      children: [
        if (!animated)
          FadeTransition(
            opacity: fadeOut,
            child: _LoadingWidget(
              showBackButtonWhileTimesDone:
                widget.showBackButtonWhileTimesDone,
              onBackButtonPressed: widget.onBackButtonPressed,
            ),
          ),
        if (completed)
          FadeTransition(
            opacity: fadeIn,
            child: ScaleTransition(
              scale: fadeIn,
              child: widget.builder(data),
            ),
          ),
      ],
    );
    return PopScope(
      canPop: false,
      child: Scaffold(body: SafeArea(child: contentView)),
    );
  }

  @override
  void dispose() {
    animator.dispose();
    super.dispose();
  }
}

/// 加载动画
class _LoadingWidget extends StatelessWidget {
  const _LoadingWidget({
    required this.showBackButtonWhileTimesDone,
    this.onBackButtonPressed,
  });
  final int showBackButtonWhileTimesDone;
  final VoidCallback? onBackButtonPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              LottieBuilder.asset('assets/loading_lottie.json'),
            ],
          ),
        ),
        _FadeButton(
          duration: showBackButtonWhileTimesDone,
          onPressed: onBackButtonPressed,
        )
      ],
    );
  }
}

/// 显示"支付中..."字符动画
class _LoadingtextWidget extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _LoadingtextWidgetState();
}

class _LoadingtextWidgetState extends State<_LoadingtextWidget> {
  String dots = '...';
  Timer? timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      timer = Timer.periodic(const Duration(seconds: 1), onCountDown);
    });
  }

  void onCountDown(Timer t) {
    if (!mounted) return;
    setState(() {
      if (dots.isEmpty) {
        dots = '...';
      } else {
        dots = dots.substring(0, dots.length - 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      '${t.finance.payingTips}$dots',
      style: const TextStyle(fontSize: 18),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}

class _FadeButton extends StatelessWidget {
  const _FadeButton({ required this.duration,this.onPressed });
  final int duration;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.delayed(Duration(seconds: duration)),
      builder: (_, snapshot) {
        return AnimatedOpacity(
          opacity: snapshot.connectionState == ConnectionState.waiting ? 0 : 1,
          duration: const Duration(milliseconds: 200),
          child: ActionButton(
            text: t.common.goHome,
            margin: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
            onPressed: () {
              if (onPressed != null) {
                onPressed?.call();
              } else {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
          ),
        );
      },
    );
  }
}