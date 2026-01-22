import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../i18n/strings.g.dart';
import '../models/order.dart';
import '../providers/apis.dart';
import '../utils/colors.dart';
import '../utils/dialogs.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../widgets/orders.dart';
import 'pin_code_verify.dart';

/// 嵌入网页等待支付
class EmbeddedWebWaitingPaymentPage extends ConsumerWidget {
  const EmbeddedWebWaitingPaymentPage({super.key, required this.order});

  /// 转账单号
  final ExternalOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(
      apiGetExternalOrderDetailProvider(order.id, 'MERCHANT_COLLECTION'),
    );
    final child = switch (detail) {
      AsyncValue(isLoading: true) => const Center(
        child: CupertinoActivityIndicator(),
      ),
      AsyncData(:final value) => _DetailView(orderDetail: value, order: order),
      AsyncValue(:final error) => ErrorWidget(error!),
    };

    return Scaffold(
      appBar: AppBar(title: Text(t.common.detail)),
      body: SafeArea(child: child),
    );
  }
}

class _DetailView extends ConsumerWidget {
  const _DetailView({required this.orderDetail, required this.order});
  final ExternalOrderDetail orderDetail;
  final ExternalOrder order;

  Future<void> goToPay(WidgetRef ref) async {
    final password = await showPinCodeVerify(ref);
    if (password == null) return;
    if (!ref.context.mounted) return;
    ref.context.pushReplacementNamed(
      AppRoute.embeddedWeb.name,
      extra: {'order': order, 'password': password},
    );
  }

  Future<void> onCancelPay(WidgetRef ref) async {
    try {
      final cancelled = await showAppDialog(
        titleText: t.common.tips,
        contentText: t.common.confirmToDelete,
        confirmButtonText: t.common.confirm,
      );
      if (cancelled != true) {
        return;
      }

      showLoading();
      await ref.read(apiCancelExternalOrderProvider(orderDetail.bizNo).future);
      if (!ref.context.mounted) return;
      ref.context.pop();
    } catch (e) {
      showErrorToast(e);
    } finally {
      hideLoading();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    final amountView = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 38),
      child: Text.rich(
        TextSpan(
          text: '-${orderDetail.amount}',
          style: textTheme.titleLarge?.copyWith(
            fontSize: 32,
            fontWeight: FontWeight.w500,
            color: Colors.red,
          ),
          children: [
            TextSpan(
              text: ' ${orderDetail.currency}',
              style: textTheme.bodyLarge?.copyWith(color: Colors.red),
            ),
          ],
        ),
      ),
    );
    final topView = OrderDetailCard(
      asset: 'assets/transfer_trans.png',
      title: t.transfer.self,
      content: amountView,
      statusText: orderDetail.localizedStatusText,
      statusColor: orderDetail.statusColor,
    );

    final bottomView = Container(
      margin: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: buildExternalOrderDetailTiles(orderDetail)),
    );

    final waitPaymentButtons = Column(
      children: [
        ActionButton(
          text: t.common.goToPay,
          margin: EdgeInsets.zero,
          onPressed: () => goToPay(ref),
        ),
        TextButton(
          onPressed: () => onCancelPay(ref),
          child: Text(
            t.common.cancel,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.primary),
          ),
        ),
      ],
    );

    final contentView = SingleChildScrollView(
      child: Column(spacing: 20, children: [topView, bottomView]),
    );

    return Column(
      spacing: 15,
      children: [
        Expanded(child: contentView),
        waitPaymentButtons,
      ],
    );
  }
}
