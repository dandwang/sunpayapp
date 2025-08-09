import 'package:flutter/material.dart';
import '../extensions/text_style.dart';

import '../i18n/strings.g.dart';
import '../models/order.dart';
import '../utils/colors.dart';

enum PaymentStatus { processing, succeed, failed }

enum PaymentType {
  /// 转账
  transfer,
  /// 兑汇
  exchange,
  ///
  scanToPay,
  /// 话费充值
  phoneBill,
  /// 水费充值
  waterBill,
  /// 电费充值
  elecBill,
  thunes,
}

abstract class PaymentResult extends IOrderDetailView {
  PaymentResult({
    required this.orderId,
    required this.status,
    required this.type,
  });

  final String orderId;
  final PaymentStatus status;
  final PaymentType type;
}

class ThunesTransferResult extends PaymentResult {
  final String? coin;
  final String? amount;
  final String? fee;
  final String? rate;

  ThunesTransferResult({
    required super.orderId,
    required super.status,
    this.coin,
    this.amount,
    this.fee,
    this.rate,
  }) : super(type: PaymentType.thunes);

  factory ThunesTransferResult.failed(String orderId) {
    return ThunesTransferResult(orderId: orderId, status: PaymentStatus.failed);
  }

  @override
  List<OrderDetailItem> detailItems() {
    return switch (status) {
      PaymentStatus.failed => [OrderDetailItem(t.transfer.orderId, orderId)],
      _ => [
        OrderDetailItem(t.transfer.orderId, orderId),
        OrderDetailItem(t.transfer.amount, '$amount $coin'),
        OrderDetailItem(t.transfer.fees, '$fee $coin'),
        OrderDetailItem(t.bill.exchangeRate, '$rate'),
      ],
    };
  }

  @override
  Widget buildHeader() {
    if (status == PaymentStatus.failed) {
      return Text(t.error.common.network, style: const TextStyle().grey8F());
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
              color: AppColors.red,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(coin!, style: const TextStyle().large().grey8F()),
        ],
      ),
    );
  }
}
