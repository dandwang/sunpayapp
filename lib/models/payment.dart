import 'package:sunpay/models/order.dart';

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
  recharge,
  ///
  scanToPay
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