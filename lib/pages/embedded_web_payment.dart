import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../i18n/strings.g.dart';
import '../models/order.dart';
import '../pages/payment_processing.dart';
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
    return PaymentProcessingPage(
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
