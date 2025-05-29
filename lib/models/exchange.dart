
import 'package:sunpay/models/payment.dart';

class ExchangeResult extends PaymentResult {
  ExchangeResult({
    required super.orderId, 
    required super.status, 
  }): super(type: PaymentType.exchange);
}