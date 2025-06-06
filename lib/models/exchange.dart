import 'dart:math';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:sunpay/models/order.dart';
import 'package:sunpay/models/payment.dart';

class ExchangeCoinPair {
  ExchangeCoinPair({
    this.uid,
    required this.from,
    required this.to,
    required this.enabled,
    required this.kycLevel,
    required this.baseCoin,
    required this.exchanged
  });

  factory ExchangeCoinPair.from(Map object) {
    final coinPair = ExchangeCoinPair(
      uid: object['bizNo'],
      from: ExchangeCoin(
        calculate: object['basicCalculate'] ?? 4,
        currency: object['basicCurrency'],
        display: object['basicDisplay'] ?? 4
      ),
      to: ExchangeCoin(
        calculate: object['calCalculate'] ?? 4,
        currency: object['calCurrency'],
        display: object['calDisplay'] ?? 4
      ),
      enabled: object['outStatus'] == 1,
      kycLevel: object['kycLevel'],
      baseCoin: object['basicCurrency'],
      exchanged: false
    );
    coinPair.rawData = object;
    coinPair.canExchange = object['inStatus'] == 1;
    coinPair.range = [
      Decimal.parse(object['outMin']),
      Decimal.parse(object['outMax'])
    ];
    return coinPair;
  }

  /// 交换
  ExchangeCoinPair exchange() {
    if (exchanged) {
      return ExchangeCoinPair.from(rawData);
    }
    final coinPair = ExchangeCoinPair(
      uid: uid,
      from: to,
      to: from,
      enabled: rawData['inStatus'] == 1,
      kycLevel: rawData['kycLevel'],
      baseCoin: baseCoin,
      exchanged: true
    );
    coinPair.canExchange = rawData['outStatus'] == 1;
    coinPair.rawData = rawData;
    coinPair.range = [
      Decimal.parse(rawData['inMin']),
      Decimal.parse(rawData['inMax'])
    ];
    return coinPair;
  }

  /// 原始数据
  late final Map rawData;

  /// 唯一标识
  final String? uid;

  /// 兑出币种
  final ExchangeCoin from;

  /// 兑入币种
  final ExchangeCoin to;

  /// 是否允许兑换
  final bool enabled;

  /// 兑换区间
  late final List<Decimal> range;
  bool inRange(Decimal outAmount) {
    /// 卖出
    // if (baseCoin == from.currency) {
    //   if (outAmount < range[0] || outAmount > range[1]) {
    //     throw t.exchange.limit(lower: '${range[0]} ${from.currency}', upper: '${range[1]} ${from.currency}');
    //   }
    // }
    // /// 买入
    // else {
    //   final lowerBound = Decimal.parse(rawData['inRate']) * range[0];
    //   final upperBound = Decimal.parse(rawData['inRate']) * range[1];
    //   if (outAmount < lowerBound || outAmount > upperBound) {
    //     throw t.exchange.limit(lower: '$lowerBound ${from.currency}', upper: '$upperBound ${from.currency}');
    //   }
    // }
    return true;
  }

  /// kyc
  final int kycLevel;

  /// 汇率
  Decimal get rate {
    /// 卖出
    if (baseCoin == from.currency) {
      return Decimal.parse(rawData['outRate']);
    }
    return (Decimal.one / Decimal.parse(rawData['inRate'])).toDecimal(scaleOnInfinitePrecision: to.display);
  }
  String get exchangeCoinDisplay {
    return '(1 ${from.currency} = $rate ${to.currency})';
  }

  /// 支持交换
  late final bool canExchange;
  final bool exchanged;

  /// 基准货币
  final String baseCoin;
  int get calPrecision => baseCoin == from.currency ? from.calculate : to.calculate;
  int get disPrecision => baseCoin == from.currency ? from.display : to.display;

  /// 通过买入金额, 计算卖出金额
  String outAmountBase(Decimal inAmount) {
    if (baseCoin == to.currency) {
      return (inAmount * Decimal.parse(rawData['inRate']))
        .ceil(scale: from.display)
        .toString();
    }
    return (inAmount / Decimal.parse(rawData['outRate']))
      .toDecimal(scaleOnInfinitePrecision: max(from.display, from.calculate) + 1)
      .ceil(scale: from.display)
      .toString();
  }

  /// 通过卖出金额, 计算买入金额
  String inAmountBase(Decimal outAmount) {
    if (baseCoin == from.currency) {
      return (Decimal.parse(rawData['outRate']) * outAmount).truncate(scale: to.display).toString();
    }
    return (rate * outAmount).truncate(scale: to.display).toString();
  }
}

class ExchangeCoin {
  ExchangeCoin({
    required this.calculate,
    required this.currency,
    required this.display
  });

  /// 计算精度
  final int calculate;
  /// 币种
  final String currency;
  /// 显示精度
  final int display;
}

// final data = TransferPreview(
//           user: account!, 
//           amount: amount!, 
//           coin: coin!.currencyCode,
//           fees: fees,
//           remark: ref.read(remarkProvider)
//         );

class ExchangePreview {
  ExchangePreview({
    required this.inCoin,
    required this.inAmount,
    required this.outCoin,
    required this.outAmount
  });

  final String inCoin;
  final String inAmount;
  final String outCoin;
  final String outAmount;
}

class ExchangeResult extends PaymentResult {
  ExchangeResult({
    required super.orderId, 
    required super.status, 
  }): super(type: PaymentType.exchange);

  @override
  List<LabelValue> listTiles() => [
    LabelValue('label1', 'value1'),
    LabelValue('label2', 'value2'),
    LabelValue('label3', 'value3'),
    LabelValue('label4', 'value4'),
    LabelValue('label5', 'value5'),
    LabelValue('label6', 'value6'),
  ];

  @override
  Widget buildHeader() {
    return const SizedBox();
  }
}