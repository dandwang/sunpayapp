// import 'package:freezed_annotation/freezed_annotation.dart';

// part 'qrcode.freezed.dart';
// part 'qrcode.g.dart';

import 'package:flutter/material.dart';
import 'package:sunpay/extensions/text_style.dart';
import 'package:sunpay/widgets/images.dart';

import '../i18n/strings.g.dart';
import '../utils/colors.dart';
import 'order.dart';
import 'payment.dart';

enum ReceiveQrcode {
  personal(type: 'RCP'),
  bakong(type: 'BKT');

  final String type;
  const ReceiveQrcode({required this.type});
  factory ReceiveQrcode.fromString(String type) =>
      ReceiveQrcode.values.firstWhere((x) => x.type == type);
}

class QrcodePaymentResult extends PaymentResult {
  final String? symbol;
  final String? amount;
  final String? remark;
  final String? icon;
  final String? merchantName;

  QrcodePaymentResult({
    required super.orderId,
    required super.status,
    this.symbol,
    this.amount,
    this.remark,
    this.icon,
    this.merchantName,
  }) : super(type: PaymentType.transfer);

  factory QrcodePaymentResult.failed(String orderId) {
    return QrcodePaymentResult(orderId: orderId, status: PaymentStatus.failed);
  }

  @override
  Widget? buildTitle(BuildContext context) {
    if (status == PaymentStatus.failed) {
      return null;
    }
    return Column(
      children: [
        UriImage(icon, size: 40),
        const SizedBox(height: 4),
        Text(merchantName ?? '')
      ],
    );
  }

  @override
  List<OrderDetailItem> detailItems(BuildContext context) {
    return switch (status) {
      PaymentStatus.failed => [OrderDetailItem(t.transfer.orderId, orderId)],
      _ => [
        OrderDetailItem(t.transfer.orderId, orderId),
        OrderDetailItem(t.transfer.status, t.common.success),
        OrderDetailItem(t.transfer.amount, '$amount $symbol'),
        OrderDetailItem(t.transfer.remark, remark ?? '--'),
      ],
    };
  }

  @override
  Widget buildHeader(BuildContext context) {
    if (status == PaymentStatus.failed) {
      return Text(
        t.error.common.network,
        style: const TextStyle().grey8F(),
      );
    }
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
