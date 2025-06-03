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

class RechargeModel {
  RechargeModel._(this._rules, {
    required this.availableCoins,
    required this.products
  });
  factory RechargeModel.from(Map object) {
    final rules = (object['carrierRules'] as Map).map<String, _Rule>((k, v) {
      return MapEntry(k, _Rule(rules: (v as List).map<String>((e) => '$e').toList()));
    });
    final products = (object['products'] as Map).map((k, v) {
      return MapEntry('$k', (v as List).map((e) => RechargeProduct.from(e)).toList());
    });
    return RechargeModel._(
      rules, 
      availableCoins: (object['payCurrency'] as String).split(','),
      products: products
    );
  }
  
  final List<String> availableCoins;
  final Map<String, _Rule> _rules;
  final Map<String, List<RechargeProduct>> products;

  List<RechargeProduct>? findProducts(String prefix) {
    for (final rule in _rules.entries) {
      if (rule.value.rules.contains(prefix)) {
        final findKey = rule.key;
        return products[findKey];
      }
    }
    return null;
  }
}

class _Rule {
  _Rule({
    required this.rules
  });
  final List<String> rules;
}

class RechargeProduct {
  RechargeProduct._({
    required this.id,
    required this.amount,
    required this.coin,
    required this.enabled
  });

  factory RechargeProduct.from(Map object) {
    return RechargeProduct._(
      id: object['productId'], 
      amount: object['amount'], 
      coin: object['currency'], 
      enabled: object['status'] == 1
    );
  }

  final String id;
  final String amount;
  final String coin;
  final bool enabled;
}