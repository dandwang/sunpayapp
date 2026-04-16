import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../i18n/strings.g.dart';
import '../models/order.dart';
import '../providers/apis.dart';
import '../providers/pay_crypto.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../widgets/buttons.dart';
import '../widgets/orders.dart';

/// 嵌入网页支付
class EmbeddedWebPaymentPage extends ConsumerWidget {
  const EmbeddedWebPaymentPage({
    super.key,
    required this.password,
    required this.order,
  });
  final String password;
  final ExternalOrder order;

  /// Pay
  Future<ExternalOrderDetail?> onPay(WidgetRef ref) async {
    try {
      // sign order
      final signature = await ref
          .read(payCryptoInstanceProvider.notifier)
          .sign(order.clientSign);
      // pay order
      await ref.read(
        apiPayExternalOrderProvider(
          orderId: order.id,
          symbol: order.symbol,
          amount: order.amount,
          bizType: order.bizType,
          password: password,
          clientSign: signature,
        ).future,
      );
      final result = await ref.read(
        apiGetExternalOrderDetailProvider(
          order.id,
          'MERCHANT_COLLECTION',
        ).future,
      );
      return result;
    } catch (e) {
      showErrorToast(e);
      return null;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _EmbeddedWebPaymentWidget(
      request: () => onPay(ref),
      onBackButtonPressed: () => context.pop(),
      builder: (data) {
        return data != null
            ? _SucceedWidget(data)
            : _FailedWidget(t.common.failure, order.id);
      },
    );
  }
}

/// 支付中状态页面
/// 
/// 1. 包含支付中动画
/// 
/// 2. [showBackButtonWhileTimesDone]倒计时后显示返回按钮
/// 
/// 3. [onBackButtonPressed] 点击返回按钮回调, 为空时默认返回首页
class _EmbeddedWebPaymentWidget<T> extends StatefulWidget {
  const _EmbeddedWebPaymentWidget({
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
  State<StatefulWidget> createState() => __EmbeddedWebPaymentWidgetState<T>();
}

class __EmbeddedWebPaymentWidgetState<T> extends State<_EmbeddedWebPaymentWidget<T>> with TickerProviderStateMixin {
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

class _SucceedWidget extends StatelessWidget {
  const _SucceedWidget(this.orderDetail);
  final ExternalOrderDetail orderDetail;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    /// bottom buttons
    final bottomButtons = Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          ActionButton(
            text: t.common.finish,
            onPressed: () {
              context.pop();
            },
          ),
        ],
      ),
    );

    Widget child = Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 15),
      padding: const EdgeInsets.only(top: kToolbarHeight),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        spacing: 5,
        children: [
          Text(
            t.common.success,
            style: textTheme.bodyLarge?.copyWith(fontSize: 20),
          ),
          Text(
            '-${orderDetail.amount} ${orderDetail.currency}',
            style: textTheme.titleLarge?.copyWith(
              color: Colors.red,
              fontSize: 24,
            ),
          ),
          Column(children: buildExternalOrderDetailTiles(orderDetail)),
        ],
      ),
    );
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: kToolbarHeight),
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: kToolbarHeight),
                    child,
                  ],
                ),
                Image.asset('assets/pay_succeeded.png'),
              ],
            ),
          ),
        ),
        bottomButtons,
      ],
    );
  }
}

class _FailedWidget extends StatelessWidget {
  const _FailedWidget(this.title, this.transferCode);
  final String title;
  final String transferCode;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    Widget child = Column(
      children: [
        Text(title, style: textTheme.bodyMedium?.copyWith(fontSize: 20)),
        Text(
          t.finance.payFailedTips,
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.greyBB,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 40),
        buildTile(t.bill.bizNo, transferCode),
      ],
    );

    child = Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        child,
        Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: ActionButton(
            text: t.common.finish,
            onPressed: () {
              context.pop();
            },
          ),
        ),
      ],
    );

    child = Container(
      width: double.infinity,
      margin: const EdgeInsets.only(
        left: 15,
        right: 15,
        bottom: 24,
        top: kToolbarHeight * 2,
      ),
      padding: const EdgeInsets.only(top: kToolbarHeight),
      decoration: const BoxDecoration(
        image: DecorationImage(
          fit: BoxFit.cover,
          image: AssetImage('assets/payment_bg.png'),
        ),
      ),
      child: child,
    );

    return Stack(
      children: [
        child,
        Align(
          alignment: const Alignment(0, -0.85),
          child: Image.asset('assets/pay_failed.png'),
        ),
      ],
    );
  }
}
