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
}

abstract class PaymentResult {
  PaymentResult({
    required this.orderId,
    required this.status,
    required this.type
  });

  final String orderId;
  final PaymentStatus status;
  final PaymentType type;
}