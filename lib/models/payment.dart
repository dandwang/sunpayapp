import 'package:flutter/widgets.dart';

enum PaymentStatus {
  processing,
  succeed,
  failed
}

enum PaymentType {
  /// 转账
  transfer,
  /// 兑汇
  exchange,
  /// 充值
  recharge
}

abstract class PaymentResult {
  PaymentResult({
    required this.orderId,
    required this.status,
    required this.type,
  });

  final String orderId;
  final PaymentStatus status;
  final PaymentType type;

  /// 金额与币种
  Widget get amountView;

  /// Sub-class must be implemented it.
  List<LabelValue> lableValues();
}

class LabelValue {
  LabelValue(this.label, this.value);
  final String label;
  final String value;
}