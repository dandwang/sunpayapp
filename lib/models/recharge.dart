import 'package:sunpay/models/payment.dart';

class RechargeResult extends PaymentResult {
  RechargeResult({
    required super.orderId, 
    required super.status, 
  }): super(type: PaymentType.recharge);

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