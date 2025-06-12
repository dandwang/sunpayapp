import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/models/payment.dart';
import 'package:sunpay/pages/payment_result.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/buttons.dart';

/// 显示支付过程动画
/// 
/// [accountId] 用户ID, 用于展示
/// 
/// [asyncPayment] 异步支付请求, 需要外部处理异常
/// 
/// 无需关心返回值, 请求成功失败都会自动跳转[PaymentResultPage]页面
Future<void> showPaymentProcess({
  required BuildContext context,
  required String accountId,
  required Future<PaymentResult> Function() asyncPayment,
}) async {
  final page = _PaymentProcessPage(
    accountId: accountId,
    asyncPayment: asyncPayment,
  );
  final route = MaterialPageRoute(builder: (_) => page);
  Navigator.of(context).push(route);
}

class _PaymentProcessPage extends StatefulWidget {
  const _PaymentProcessPage({ 
    required this.accountId,
    required this.asyncPayment,
  });
  final String accountId;
  final Future<PaymentResult> Function() asyncPayment;

  @override
  State<StatefulWidget> createState() => _PaymentProcessPageState();
}

class _PaymentProcessPageState extends State<_PaymentProcessPage> {

  @override
  void initState() {
    super.initState();
    asyncRun();
  }

  asyncRun() async {
    final result = await widget.asyncPayment();
    context.goNamed(
      AppRoute.paymentResult.name, 
      extra: result,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(automaticallyImplyLeading: false,),
        body: Column(
          children: [
            const SizedBox(width: double.infinity, height: kToolbarHeight,),
            Image.asset('assets/transfer_trans.png'),
            const SizedBox(height: 5),
            Text(widget.accountId, style: const TextStyle(fontSize: 16),),
            const Spacer(),
            _AnimationWidget(),
            const Spacer(),
            Image.asset('assets/dollar_filled.png'),
            const Spacer(),
            _BackHomeButton(),
            const SizedBox(height: 40,)
          ],
        ),
      )
    );
  }
}

class _AnimationWidget extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _AnimationWidgetState();
}

class _AnimationWidgetState extends State<_AnimationWidget> {

  Timer? timer;
  final List assetNames = [
    'arrow_up_lint4.png',
    'arrow_up_lint3.png',
    'arrow_up_lint2.png',
    'arrow_up_lint1.png',
  ];

  @override
  void initState() {
    super.initState();
    Future(() => start());
  }

  start() {
    timer = Timer.periodic(
      const Duration(milliseconds: 500), 
      (_) {
        final first = assetNames.removeAt(0);
        assetNames.add(first);
        if (mounted) {
          setState(() {});
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(assetNames.length, (index) {
        return Image.asset('assets/${assetNames[index]}');
      })
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    timer = null;
    super.dispose();
  }
}

class _BackHomeButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder(
      future: Future.delayed(const Duration(seconds: 5)), 
      builder: (_, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return StateButton(
            label: t.paymentProcess.backHome, 
            state: ButtonState.enabled,
            onPressed: () {
              context.goNamed(AppRoute.home.name);
            },
          );
        }
        return const SizedBox(height: 44,);
      }
    );
  }
}