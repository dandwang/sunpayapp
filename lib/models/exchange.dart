import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../extensions/date_time.dart';
import '../extensions/text_style.dart';
import '../i18n/strings.g.dart';
import '../models/order.dart';
import '../models/payment.dart';
import '../utils/colors.dart';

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
    /// 兑出
    if (baseCoin == from.currency) {
      return Decimal.parse(rawData['outRate']);
    }
    return (Decimal.one / Decimal.parse(rawData['inRate'])).toDecimal(scaleOnInfinitePrecision: to.display);
  }

  /// 汇率换算
  String get exchangeRateDisplay {
    /// 兑入
    if (baseCoin == to.currency) {
      return '${rawData['inRate']} (1 ${to.currency} = ${rawData['inRate']} ${from.currency})';  
    }
    /// 兑出
    // final rate_ = (Decimal.one / Decimal.parse(rawData['outRate'])).toDecimal(scaleOnInfinitePrecision: from.display);
    return '${rawData['outRate']} (1 ${from.currency} = ${rawData['outRate']} ${to.currency})';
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

  /// 限制金额
  String limitAmount() {
    /// 兑入
    if (baseCoin == to.currency) {
      return '${range[0]} ~ ${range[1]}';
    }
    return '${inAmountBase(range[0])} ~ ${inAmountBase(range[1])}';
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

class ExchangePreview {
  ExchangePreview({
    required this.inCoin,
    required this.inAmount,
    required this.outCoin,
    required this.outAmount,
    required this.bizNo,
    required this.rate,
    required this.displayRate
  });

  final String inCoin;
  final String inAmount;
  final String outCoin;
  final String outAmount;
  final String bizNo;
  final String rate;
  final String displayRate;
}

class ExchangePaymentResult extends PaymentResult {
  ExchangePaymentResult({
    required super.orderId, 
    required super.status, 
    this.billNo,
    this.dateTime,
    this.inAmount,
    this.inCoin,
    this.outAmount,
    this.outCoin,
    this.rate,
    this.state
  }): super(type: PaymentType.exchange);

  factory ExchangePaymentResult.from(Map object) {
    return ExchangePaymentResult(
      orderId: object['bizNo'],
      status: PaymentStatus.succeed,
      billNo: object['billNo'],
      inAmount: object['inAmount'],
      inCoin: object['inCurrency'],
      outAmount: object['outAmount'],
      outCoin: object['outCurrency'],
      rate: object['price'],
      state: object['status'],
      dateTime: DateTime.fromMillisecondsSinceEpoch(object['completionTime'] ?? object['createTime'])
    );
  }

  factory ExchangePaymentResult.failed(String orderId) {
    return ExchangePaymentResult(
      orderId: orderId, 
      status: PaymentStatus.failed,
    );
  }

  final String? billNo;
  final DateTime? dateTime;
  final String? inAmount;
  final String? inCoin;
  final String? outAmount;
  final String? outCoin;
  final String? rate;
  final int? state;

  @override
  List<OrderDetailItem> detailItems() {
    if (status == PaymentStatus.failed) {
      return [OrderDetailItem(t.exchange.orderId, orderId, copyText: orderId)];
    }
    return [
      OrderDetailItem(t.exchange.orderId, orderId, copyText: orderId),
      OrderDetailItem(t.exchange.transactionDate, dateTime?.formatted(week: false) ?? ''),
      OrderDetailItem(t.exchange.taskId, billNo!, copyText: billNo),
      OrderDetailItem(t.exchange.receivedAmount, '$inAmount $inCoin'),
      OrderDetailItem(t.exchange.transferAmount, '$outAmount $outCoin'),
      OrderDetailItem(t.exchange.rate, rate!),
    ];
  }

  @override
  Widget buildHeader() {
    if (status == PaymentStatus.failed) {
      return Text(
        t.error.common.network,
        style: const TextStyle().grey8F(),
      );
    }
    final outView = SizedBox(
      height: 42,
      child: Row(
        spacing: 5,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '-$outAmount',
            style: const TextStyle().size(20).bold().colored(AppColors.primary),
          ),
          Text(
            outCoin!, 
            style: const TextStyle().size(14).grey8F(),
          ),
        ],
      ),
    );
    final inView = SizedBox(
      height: 42,
      child: Row(
        spacing: 5,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '+$inAmount',
            style: const TextStyle(
              fontSize: 34,
              color: AppColors.text,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            inCoin!, 
            style: const TextStyle().size(16).grey8F(),
          ),
        ],
      ),
    );
    return Column(
      children: [
        outView,
        inView
      ],
    );
  }
}