import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../extensions/date_time.dart';
import '../extensions/text_style.dart';
import '../i18n/strings.g.dart';
import '../models/order.dart';
import '../models/payment.dart';
import '../utils/colors.dart';

class ExchangeCurrencyPair {
  ExchangeCurrencyPair({
    required this.bizNo,
    required this.fromCurrency,
    required this.toCurrency,
    required this.rate,
    required this.baseCurrency,
    required this.range,
  });

  /// 基础币种兑出
  factory ExchangeCurrencyPair.from(Map object) {
    final outRate = Decimal.parse(object['outRate']);
    final range = [
      outRate * Decimal.parse(object['outMin']),
      outRate * Decimal.parse(object['outMax']),
    ];
    return ExchangeCurrencyPair(
      bizNo: object['bizNo'],
      fromCurrency: ExchangeCurrency.fromBasic(object),
      toCurrency: ExchangeCurrency.fromCalculate(object),
      rate: outRate,
      baseCurrency: object['basicCurrency'],
      range: range,
    );
  }

  /// 基础币种兑入
  factory ExchangeCurrencyPair.inverseFrom(Map object) {
    final inRate = Decimal.parse(object['inRate']);
    final range = [
      Decimal.parse(object['inMin']),
      Decimal.parse(object['inMax']),
    ];

    return ExchangeCurrencyPair(
      bizNo: object['bizNo'],
      fromCurrency: ExchangeCurrency.fromCalculate(object),
      toCurrency: ExchangeCurrency.fromBasic(object),
      rate: inRate,
      baseCurrency: object['basicCurrency'],
      range: range,
    );
  }
  
  final String bizNo;
  final ExchangeCurrency fromCurrency;
  final ExchangeCurrency toCurrency;
  final Decimal rate;
  final String baseCurrency;

  /// 兑入币种限额范围
  final List<Decimal> range;
  String rangeText({ bool showCurrency = true, }) {
    if (showCurrency) {
      return '${range[0]} ~ ${range[1]} ${toCurrency.symbol}';
    }
    return '${range[0]} ~ ${range[1]}';
  }

  /// 汇率
  String get rateText {
    /// 基础币种兑出
    if (fromCurrency.symbol == baseCurrency) {
      return '$rate (1 ${fromCurrency.symbol} = $rate ${toCurrency.symbol})';
    }
    /// 基础币种兑入
    return '$rate (1 ${toCurrency.symbol} = $rate ${fromCurrency.symbol})';
  }

  /// 计算兑出金额
  /// 
  /// [inAmount] 兑入金额
  Decimal outAmountBase(String inAmount) {
    /// 基础币种兑出
    if (fromCurrency.symbol == baseCurrency) {
      return (Decimal.parse(inAmount) / rate)
          .toDecimal(scaleOnInfinitePrecision: fromCurrency.calculatePrecision)
          .ceil(scale: fromCurrency.displayPrecision);
    }
    /// 基础币种兑入
    return (Decimal.parse(inAmount) * rate).ceil(scale: fromCurrency.displayPrecision);
  }
}

class ExchangeCurrency {
  ExchangeCurrency({
    required this.symbol,
    required this.displayPrecision,
    required this.calculatePrecision,
  });

  /// 基础币种
  factory ExchangeCurrency.fromBasic(Map object) {
    return ExchangeCurrency(
      symbol: object['basicCurrency'], 
      displayPrecision: object['basicDisplay'], 
      calculatePrecision: object['basicCalculate'], 
    );
  }

  /// 计算币种
  factory ExchangeCurrency.fromCalculate(Map object) {
    return ExchangeCurrency(
      symbol: object['calCurrency'], 
      displayPrecision: object['calDisplay'], 
      calculatePrecision: object['calCalculate'], 
    );
  }

  final String symbol;
  final int displayPrecision;
  final int calculatePrecision;
}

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
  List<String> limitAmount() {
    /// 兑入
    if (baseCoin == to.currency) {
      return [range[0].toString(), range[1].toString()];
    }
    return [inAmountBase(range[0]), inAmountBase(range[1])];
  }

  /// 通过卖出金额, 计算买入金额
  String inAmountBase(Decimal outAmount) {
    if (baseCoin == from.currency) {
      return (Decimal.parse(rawData['outRate']) * outAmount)
          .truncate(scale: to.display)
          .toString();
    }
    return (outAmount / Decimal.parse(rawData['inRate']))
        .toDecimal(scaleOnInfinitePrecision: to.display)
        .toString();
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
  List<OrderDetailItem> detailItems() => [
    OrderDetailItem(t.exchange.orderId, orderId),
    OrderDetailItem(t.exchange.transactionDate, dateTime?.formatted(week: false) ?? ''),
    OrderDetailItem(t.exchange.taskId, billNo!),
    OrderDetailItem(t.exchange.receivedAmount, '$inAmount $inCoin'),
    OrderDetailItem(t.exchange.transferAmount, '$outAmount $outCoin'),
    OrderDetailItem(t.exchange.rate, rate!),
  ];

  @override
  Widget? buildHeader() {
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
            style: const TextStyle().size(20).bold().colored(AppColors.red),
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