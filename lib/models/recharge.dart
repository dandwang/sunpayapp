import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:sunpay/extensions/text_style.dart';
import 'package:sunpay/models/order.dart';
import 'package:sunpay/models/payment.dart';
import 'package:sunpay/utils/colors.dart';

class RechargeResult extends PaymentResult {
  RechargeResult({
    required super.orderId, 
    required super.status, 
    this.billNo,
    this.amount,
    this.coin,
    this.carrier,
    this.tel,
    this.payAmount,
    this.payCoin,
    this.rate,
    this.dateTime,
  }): super(type: PaymentType.recharge);

  factory RechargeResult.from(Map object) {
    return RechargeResult(
      orderId: object['orderNo'],
      billNo: object['dcBillNo'],
      amount: object['amount'],
      coin: object['currency'],
      carrier: object['carrier'],
      tel: "${object['mobileArea']} ${object['mobileNo']}",
      payAmount: object['payAmount'],
      payCoin: object['payCurrency'],
      rate: object['payRate'] == '1' ? null : object['payRate'],
      dateTime: DateTime.fromMillisecondsSinceEpoch(object['completeTime'] ?? object['createTime']),
      status: PaymentStatus.succeed,
    );
  }

  factory RechargeResult.failed(String orderId) {
    return RechargeResult(
      orderId: orderId, 
      status: PaymentStatus.failed,
    );
  }

  final String? billNo;
  final String? amount;
  final String? coin;
  final String? carrier;
  final String? tel;
  final String? payAmount;
  final String? payCoin;
  final String? rate;
  final DateTime? dateTime; 

  @override
  Widget buildHeader() {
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
          Text(
            coin!, 
            style: const TextStyle().large().grey8F(),
          ),
        ],
      ),
    );
  }

  @override
  List<LabelValue> listTiles() {
    return switch (status) {
      PaymentStatus.failed => [
        LabelValue('订单号', orderId),
      ],
      _ => [
        LabelValue('业务单号', orderId),
        LabelValue('账单号', billNo!),
        LabelValue('充值日期', DateFormat().format(dateTime!)),
        LabelValue('充值号码', tel!),
        LabelValue('充值金额', '$amount $coin'),
        LabelValue('支付金额', '$payAmount $payCoin'),
        if (rate != null)
          LabelValue('汇率', rate!),
        LabelValue('运营商', carrier!),
      ]
    };
  }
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