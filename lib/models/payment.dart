import '../models/order.dart';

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
  ///
  scanToPay,
  /// 话费充值
  phoneBill,
  /// 水费充值
  waterBill,
  /// 电费充值
  elecBill,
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