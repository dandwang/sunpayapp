import 'package:flutter/cupertino.dart';

import '../extensions/date_time.dart';
import '../extensions/text_style.dart';
import '../i18n/strings.g.dart';
import '../models/order.dart';
import '../models/payment.dart';
import '../utils/colors.dart';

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
  }) : super(type: PaymentType.recharge);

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
      dateTime: DateTime.fromMillisecondsSinceEpoch(
        object['completeTime'] ?? object['createTime'],
      ),
      status: PaymentStatus.succeed,
    );
  }

  factory RechargeResult.failed(String orderId) {
    return RechargeResult(orderId: orderId, status: PaymentStatus.failed);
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
  Widget buildHeader(BuildContext context) {
    if (status == PaymentStatus.failed) {
      return Text(
        context.t.error.common.network,
        style: const TextStyle().grey8F(),
      );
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
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(coin!, style: const TextStyle().large().grey8F()),
        ],
      ),
    );
  }

  @override
  List<OrderDetailItem> detailItems(BuildContext context) {
    return switch (status) {
      PaymentStatus.failed => [
        OrderDetailItem(context.t.recharge.orderId, orderId),
      ],
      _ => [
        OrderDetailItem(context.t.recharge.orderId, orderId),
        OrderDetailItem(context.t.recharge.taskId, billNo!),
        OrderDetailItem(
          context.t.recharge.date,
          dateTime!.formatted(week: false),
        ),
        OrderDetailItem(context.t.recharge.telNo, tel!),
        OrderDetailItem(context.t.recharge.amount, '$amount $coin'),
        OrderDetailItem(context.t.recharge.payAmount, '$payAmount $payCoin'),
        if (rate != null) OrderDetailItem(context.t.recharge.rate, rate!),
        OrderDetailItem(context.t.recharge.carrier, carrier!),
      ],
    };
  }
}

class RechargeModel {
  RechargeModel._(
    this._rules, {
    required this.availableCoins,
    required this.products,
  });
  factory RechargeModel.from(Map object) {
    final rules = (object['carrierRules'] as Map).map<String, _Rule>((k, v) {
      return MapEntry(
        k,
        _Rule(rules: (v as List).map<String>((e) => '$e').toList()),
      );
    });
    final products = (object['products'] as Map).map((k, v) {
      return MapEntry(
        '$k',
        (v as List).map((e) => RechargeProduct.from(e)).toList(),
      );
    });
    return RechargeModel._(
      rules,
      availableCoins: (object['payCurrency'] as String).split(','),
      products: products,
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
  _Rule({required this.rules});
  final List<String> rules;
}

class RechargeProduct {
  RechargeProduct._({
    required this.id,
    required this.amount,
    required this.coin,
    required this.enabled,
  });

  factory RechargeProduct.from(Map object) {
    return RechargeProduct._(
      id: object['productId'],
      amount: object['amount'],
      coin: object['currency'],
      enabled: object['status'] == 1,
    );
  }

  final String id;
  final String amount;
  final String coin;
  final bool enabled;
}
