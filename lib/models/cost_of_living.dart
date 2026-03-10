import 'package:flutter/cupertino.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../extensions/date_time.dart';
import '../extensions/text_style.dart';
import '../i18n/strings.g.dart';
import '../models/order.dart';
import '../models/payment.dart';
import '../utils/colors.dart';
import '../common/json_converters.dart';

part 'cost_of_living.freezed.dart';
part 'cost_of_living.g.dart';

class ColDescription {
  ColDescription({
    this.bizDesc,
    this.description,
    this.title
  });

  final String? bizDesc;
  final String? description;
  final String? title;

  factory ColDescription.from(Map<String, dynamic> object) {
    return ColDescription(
      bizDesc: object['bizDesc'],
      description: object['description'],
      title: object['title']
    );
  }
}

@freezed
abstract class ElecBillConfig with _$ElecBillConfig {
  const ElecBillConfig._();

  factory ElecBillConfig({
    @JsonKey(name: 'billCurrency')
    required String coin,
    @JsonKey(name: 'billMaxAmount')
    required String maxAmount,
    @JsonKey(name: 'billMinAmount')
    required String minAmount,
    @JsonKey(name: 'billNoMax')
    required int maxLen,
    @JsonKey(name: 'billNoMin')
    required int minLen,
    @JsonKey(name: 'billUrl')
    required String demo,
    @JsonKey(name: 'payCurrency')
    required String availableCoins,
    @BoolConverter()
    required bool status
  }) = _ElecBillConfig;

  factory ElecBillConfig.fromJson(Map<String, dynamic> json)
    => _$ElecBillConfigFromJson(json);

  List<String> get coins => availableCoins.split(',');
}

@freezed
abstract class WaterBillConfig with _$WaterBillConfig {
  const WaterBillConfig._();

  factory WaterBillConfig({
    @JsonKey(name: 'billCurrency')
    required String coin,
    @JsonKey(name: 'billMaxAmount')
    required String maxAmount,
    @JsonKey(name: 'billMinAmount')
    required String minAmount,
    @JsonKey(name: 'billNoMax')
    required int maxLen,
    @JsonKey(name: 'billNoMin')
    required int minLen,
    @JsonKey(name: 'billUrl')
    required String demo,
    @JsonKey(name: 'payCurrency')
    required String availableCoins,
    @JsonKey(name: 'billNoPrefix')
    required String prefix,
    @BoolConverter()
    required bool status
  }) = _WaterBillConfig;

  factory WaterBillConfig.fromJson(Map<String, dynamic> json)
    => _$WaterBillConfigFromJson(json);

  List<String> get coins => availableCoins.split(',');
}

class SupportCountry {
  SupportCountry._({
    required this.areaNumber,
    required this.countryCode,
    required this.countryId,
    required this.currencyCode,
    required this.ename,
    required this.cname
  });

  factory SupportCountry.from(Map object) {
    return SupportCountry._(
      areaNumber: object['areaNumber'],
      countryCode: object['countryCode'],
      countryId: object['countryId'],
      currencyCode: object['currencyCode'],
      ename: object['ename'],
      cname: object['cname']
    );
  }

  final String areaNumber;
  final String countryCode;
  final String countryId;
  final String currencyCode;
  final String ename;
  final String cname;

  late final String flag;
}

class PhoneBillConfig {
  PhoneBillConfig._(
    this._rules, {
    required this.availableCoins,
    required this.products,
  });
  factory PhoneBillConfig.from(Map object) {
    final rules = (object['carrierRules'] as Map).map<String, _Rule>((k, v) {
      return MapEntry(
        k,
        _Rule(rules: (v as List).map<String>((e) => '$e').toList()),
      );
    });
    final products = (object['products'] as Map).map((k, v) {
      return MapEntry(
        '$k',
        (v as List).map((e) => PhoneBillProduct.from(e)).toList(),
      );
    });
    return PhoneBillConfig._(
      rules,
      availableCoins: (object['payCurrency'] as String).split(','),
      products: products,
    );
  }

  final List<String> availableCoins;
  final Map<String, _Rule> _rules;
  final Map<String, List<PhoneBillProduct>> products;

  List<PhoneBillProduct>? findProducts(String prefix) {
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

class PhoneBillProduct {
  PhoneBillProduct._({
    required this.id,
    required this.amount,
    required this.coin,
    required this.enabled,
  });

  factory PhoneBillProduct.from(Map object) {
    return PhoneBillProduct._(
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

class ColBillResult extends PaymentResult {

  ColBillResult({
    required super.orderId,
    required super.status,
    required super.type,
    this.payAmount,
    this.payCurrency,
    this.dcBillNo,
    this.billNo,
    this.payRate,
    this.mobileArea,
    this.mobileNo,
    this.amount,
    this.currency,
    this.createTime,
    this.payCompleteTime,
    this.completeTime,
    this.carrier,
  });

  final String? payAmount;
  final String? payCurrency;
  final String? dcBillNo;
  final String? billNo;
  final String? payRate;
  final String? mobileArea;
  final String? mobileNo;
  final String? amount;
  final String? currency;
  final DateTime? createTime;
  final DateTime? payCompleteTime;
  final DateTime? completeTime;
  final String? carrier;

  factory ColBillResult.failed(String orderId, PaymentType type) {
    return ColBillResult(
      orderId: orderId,
      status: PaymentStatus.failed,
      type: type,
    );
  }

  factory ColBillResult.from(Map<String, dynamic> json, PaymentType type) {
    return ColBillResult(
      orderId: json['orderNo'],
      status: PaymentStatus.succeed,
      type: type,
      payAmount: json['payAmount'],
      payCurrency: json['payCurrency'],
      dcBillNo: json['dcBillNo'],
      billNo: json['billNo'],
      payRate: json['rate'],
      mobileArea: json['mobileArea'],
      mobileNo: json['mobileNo'],
      amount: json['amount'] ?? json['billAmount'],
      currency: json['currency'] ?? json['billCurrency'],
      createTime: DateTime.fromMillisecondsSinceEpoch(json['createTime']),
      payCompleteTime: json['payCompleteTime'] != null
        ? DateTime.fromMillisecondsSinceEpoch(json['payCompleteTime'])
        : null,
      completeTime: json['completeTime'] != null
        ? DateTime.fromMillisecondsSinceEpoch(json['completeTime'])
        : null,
      carrier: json['carrier'],
    );
  }

  @override
  Widget? buildHeader() {
    if (status == PaymentStatus.failed) {
      return Text(
        t.error.common.network,
        style: const TextStyle().grey8F(),
      );
    }
    return Text.rich(
      TextSpan(
        text: '-$payAmount',
        style: const TextStyle(
          fontSize: 34,
          color: AppColors.red,
          fontWeight: FontWeight.w600,
        ),
        children: [
          TextSpan(text: ' $payCurrency', style: const TextStyle().large().grey8F()),
        ],
      ),
    );
  }

  @override
  List<OrderDetailItem> detailItems() {
    return switch (status) {
      PaymentStatus.failed => [
        OrderDetailItem(t.costOfLiving.orderId, orderId),
      ],
      _ => [
        if (type == PaymentType.phoneBill)
          OrderDetailItem(t.costOfLiving.taskType, t.costOfLiving.phone.self),
        if (type == PaymentType.waterBill)
          OrderDetailItem(t.costOfLiving.taskType, t.costOfLiving.water.self),
        if (type == PaymentType.elecBill)
          OrderDetailItem(t.costOfLiving.taskType, t.costOfLiving.elec.self),
        OrderDetailItem(t.costOfLiving.orderId, orderId),
        if (billNo != null)
          OrderDetailItem(t.costOfLiving.serialNo, billNo!),
        if (mobileArea != null)
          OrderDetailItem(t.costOfLiving.telNo, '$mobileArea $mobileNo'),
        OrderDetailItem(t.costOfLiving.billAmount, '$amount $currency'),
        OrderDetailItem(t.costOfLiving.payAmount, '$payAmount $payCurrency'),
        if (payRate != null) 
          OrderDetailItem(t.costOfLiving.rate, '1 $payCurrency = $payRate $currency'),
        if (carrier != null)
          OrderDetailItem(t.costOfLiving.carrier, carrier!),
        OrderDetailItem(
          t.costOfLiving.date,
          createTime!.formatted(week: false),
        ),
      ],
    };
  }
}