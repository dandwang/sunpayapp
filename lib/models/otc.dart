import 'package:flutter/material.dart';

import '../extensions/text_style.dart';
import '../i18n/strings.g.dart';
import '../utils/colors.dart';
import 'order.dart';
import 'payment.dart';

class OtcPaymentResult extends PaymentResult {
  final String? symbol;
  final String? amount;
  final String? callbackLaunchUrl;

  OtcPaymentResult({
    required super.orderId,
    required super.status,
    this.symbol,
    this.amount,
    this.callbackLaunchUrl,
  }) : super(type: PaymentType.transfer);

  factory OtcPaymentResult.failed(String orderId) {
    return OtcPaymentResult(orderId: orderId, status: PaymentStatus.failed);
  }

  @override
  List<OrderDetailItem> detailItems() {
    return switch (status) {
      PaymentStatus.failed => [OrderDetailItem(t.transfer.orderId, orderId)],
      _ => [
        OrderDetailItem(t.transfer.orderId, orderId),
        OrderDetailItem(t.transfer.status, t.common.success),
        OrderDetailItem(t.transfer.amount, '$amount $symbol'),
      ],
    };
  }

  @override
  Widget? buildHeader() {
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
              color: AppColors.red,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(symbol!, style: const TextStyle().large().grey8F()),
        ],
      ),
    );
  }
}
