
import 'package:sunpay/models/payment.dart';

/// 转账用户
class TransferUser {
  TransferUser({
    required this.id,
    this.name,
    this.isKyced = true
  });

  final String? name;
  final String id;
  final bool isKyced;
}

class TransferBank {
  TransferBank({
    required this.id,
    required this.name,
  });

  final String name;
  final String id;
}

/// 转账信息
class TransferPreview {
  TransferPreview({
    required this.user,
    required this.amount,
    required this.coin,
    this.bank,
    this.remark
  });

  final TransferUser user;
  final String amount;
  final String coin;
  final TransferBank? bank;
  final String? remark;
}

class TransferPaymentResult extends PaymentResult {
  TransferPaymentResult({
    required super.orderId, 
    required super.status,
  }): super(type: PaymentType.transfer);

  factory TransferPaymentResult.from(Map object) {
    return TransferPaymentResult(
      orderId: '',
      status: PaymentStatus.succeed
    );
  }

  @override
  List<LabelValue> lableValues() => [
    LabelValue('label1', 'value1'),
    LabelValue('label2', 'value2'),
    LabelValue('label3', 'value3'),
    LabelValue('label4', 'value4'),
    LabelValue('label5', 'value5'),
    LabelValue('label6', 'value6'),
  ];
}