import 'package:flutter/material.dart';
import 'package:sunpay/extensions/text_style.dart';

import '../i18n/strings.g.dart';
import '../utils/colors.dart';
import 'order.dart';
import 'payment.dart';

class OtcPaymentResult extends PaymentResult {
  final String? symbol;
  final String? amount;

  OtcPaymentResult({
    required super.orderId,
    required super.status,
    this.symbol,
    this.amount,
  }) : super(type: PaymentType.transfer);

  factory OtcPaymentResult.failed(String orderId) {
    return OtcPaymentResult(orderId: orderId, status: PaymentStatus.failed);
  }

  @override
  List<OrderDetailItem> detailItems(BuildContext context) {
    return switch (status) {
      PaymentStatus.failed => [OrderDetailItem(context.t.transfer.orderId, orderId)],
      _ => [
        OrderDetailItem(context.t.transfer.orderId, orderId),
        OrderDetailItem(context.t.transfer.status, t.common.success),
        OrderDetailItem(context.t.transfer.amount, '$amount $symbol'),
      ],
    };
  }

  @override
  Widget buildHeader(BuildContext context) {
    return SizedBox(
      height: 42,
      child: Row(
        spacing: 5,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '-$amount',
            style: const TextStyle(
              fontSize: 34,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(symbol!, style: const TextStyle().large().grey8F()),
        ],
      ),
    );
  }
}
