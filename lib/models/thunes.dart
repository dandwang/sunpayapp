import 'dart:convert' as convert;

import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lanton/common/extensions/string.dart';
import 'package:lanton/extensions/date_time.dart';
import 'package:lanton/extensions/map.dart';

import '../common/json_converters.dart';
import '../extensions/string.dart';
import '../i18n/strings.g.dart';
import '../utils/colors.dart';
import 'order.dart';

part 'thunes.freezed.dart';
part 'thunes.g.dart';

const thunesFiatCurrencyCode = 'USD';

@freezed
abstract class ThunesCountry with _$ThunesCountry {
  const ThunesCountry._();

  factory ThunesCountry({
    required String countryCode,
    required String countryName,
    String? countryNameCn,
    String? countryNameKm,
    String? countryNameVi,
  }) = _ThunesCountry;

  factory ThunesCountry.fromJson(Map<String, dynamic> json) =>
      _$ThunesCountryFromJson(json);

  static final china = ThunesCountry(
    countryCode: 'CHN',
    countryName: 'China',
    countryNameCn: '中国',
    countryNameKm: 'ចិន',
    countryNameVi: 'Trung Quốc',
  );

  String get name => switch (LocaleSettings.currentLocale.languageCode) {
    'zh' => countryNameCn ?? countryName,
    'km' => countryNameKm ?? countryName,
    'vi' => countryNameVi ?? countryName,
    _ => countryName,
  };

  bool canBeSearchedBy(String text) {
    final query = text.toLowerCase();
    return countryCode.toLowerCase().contains(query) ||
        name.toLowerCase().contains(query);
  }
}

@freezed
abstract class ThunesContact with _$ThunesContact {
  const ThunesContact._();

  factory ThunesContact({
    @JsonKey(name: 'templateCode') String? id,
    required String creditInfo,
    required String receiverInfo,
    String? payerInfo,
    required String withdrawCurrencyCode,
    required String withdrawCountryCode,
    required String withdrawCountryName,
    required String withdrawWayId,
    required String withdrawWayName,
  }) = _ThunesContact;

  factory ThunesContact.fromJson(Map<String, dynamic> json) =>
      _$ThunesContactFromJson(json);

  Map get credit => convert.jsonDecode(creditInfo);
  Map get receiver => convert.jsonDecode(receiverInfo);
  Map get payer => payerInfo != null ? convert.jsonDecode(payerInfo!) : {};

  String get firstName => receiver.firstName!;
  String get lastName => receiver.lastName!;
  String get idCardNumber => receiver.idCardNumber!;
  String get creditCardNumber => credit.creditCardNumber!;

  String get fullName => makeFullName(firstName, lastName);
  String get desensitizedFullName =>
      makeFullName(firstName.desensitized(1, 0), lastName.desensitized(1, 0));
  String get account => '$withdrawWayName $creditCardNumber';
  String get desensitizedAccount =>
      '$withdrawWayName ${creditCardNumber.desensitized(4, 4)}';
}

@freezed
abstract class ThunesPayer with _$ThunesPayer {
  const ThunesPayer._();

  factory ThunesPayer({
    required String payerInfo,
    required String withdrawWayId,
    required String withdrawWayName,
  }) = _ThunesPayer;

  factory ThunesPayer.fromJson(Map<String, dynamic> json) =>
      _$ThunesPayerFromJson(json);

  Map get payer => convert.jsonDecode(payerInfo);

  String get firstName => payer.firstName!;
  String get lastName => payer.lastName!;
  String get idCardNumber => payer.idCardNumber!;
  String get city => payer.city!;
  String get address => payer.address!;
  String get nationality => payer.nationality!;
  DateTime get dateOfBirth => payer.dateOfBirth!;

  String get fullName => makeFullName(firstName, lastName);
}

@freezed
abstract class ThunesRate with _$ThunesRate {
  const ThunesRate._();

  factory ThunesRate({
    required String calculateRate,
    required String sourceRate,
    required String volatilityRate,
    required String withdrawMaxAmount,
  }) = _ThunesRate;

  factory ThunesRate.fromJson(Map<String, dynamic> json) =>
      _$ThunesRateFromJson(json);
}

@freezed
abstract class ThunesFee with _$ThunesFee {
  const ThunesFee._();

  factory ThunesFee({
    required String withdrawAmount,
    required String payAmount,
    required String feeAmount,
    required int feeType,
    required String feeValue,
  }) = _ThunesFee;

  factory ThunesFee.fromJson(Map<String, dynamic> json) =>
      _$ThunesFeeFromJson(json);
}

@freezed
abstract class ThunesCurrencyConfig with _$ThunesCurrencyConfig {
  const ThunesCurrencyConfig._();

  factory ThunesCurrencyConfig({
    required String currencyCode,
    required String document,
    required List<ThunesCountryConfig> enableCountryList,
  }) = _ThunesCurrencyConfig;

  factory ThunesCurrencyConfig.fromJson(Map<String, dynamic> json) =>
      _$ThunesCurrencyConfigFromJson(json);
}

@freezed
abstract class ThunesCountryConfig with _$ThunesCountryConfig {
  const ThunesCountryConfig._();

  factory ThunesCountryConfig({
    required String countryCode,
    String? countryName,
    required List<ThunesWithdrawWayConfig> enableTypeList,
  }) = _ThunesCountryConfig;

  factory ThunesCountryConfig.fromJson(Map<String, dynamic> json) =>
      _$ThunesCountryConfigFromJson(json);
}

@freezed
abstract class ThunesWithdrawWayConfig with _$ThunesWithdrawWayConfig {
  const ThunesWithdrawWayConfig._();

  factory ThunesWithdrawWayConfig({
    required String withdrawWayId,
    required String withdrawWayName,
    required ThunesWithdrawConfig detail,
  }) = _ThunesWithdrawWayConfig;

  factory ThunesWithdrawWayConfig.fromJson(Map<String, dynamic> json) =>
      _$ThunesWithdrawWayConfigFromJson(json);
}

@freezed
abstract class ThunesWithdrawConfig with _$ThunesWithdrawConfig {
  const ThunesWithdrawConfig._();

  const factory ThunesWithdrawConfig({
    required String creditInfo,
    required String payerInfo,
    required String receiverInfo,
    required String currencyCode,
    required String countryCode,
    required String countryName,
    required String detailConfigCode,
    required int importScale,
    required String withdrawMin,
    required String withdrawMax,
    required String withdrawWayId,
    required String withdrawWayName,
  }) = _ThunesWithdrawConfig;

  factory ThunesWithdrawConfig.fromJson(Map<String, dynamic> json) =>
      _$ThunesWithdrawConfigFromJson(json);
}

@freezed
abstract class ThunesResponsedOrder with _$ThunesResponsedOrder {
  const ThunesResponsedOrder._();

  factory ThunesResponsedOrder({
    @JsonKey(name: 'withdrawCode') required String id,
    required String clientSign,
    required String calculateRate,
    required String currency,
    required String feeAmount,
    required String payAmount,
    required String withdrawAmount,
    required String withdrawCurrencyCode,
    @JsonKey(name: 'createTime')
    @EpochDateTimeConverter()
    required DateTime createdDate,
  }) = _ThunesResponsedOrder;

  factory ThunesResponsedOrder.fromJson(Map<String, dynamic> json) =>
      _$ThunesResponsedOrderFromJson(json);
}

@freezed
abstract class ThunesOrder extends IOrderDetailView with _$ThunesOrder {
  ThunesOrder._();

  factory ThunesOrder({
    @JsonKey(name: 'withdrawCode') required String id,
    required String billCode,
    required String status,
    required String statusStr,
    required String creditInfo,
    required String payerInfo,
    required String receiverInfo,
    required String payAmount,
    required String feeAmount,
    required int feeType,
    String? feeValue,
    required String withdrawAmount,
    required String withdrawCountryCode,
    String? withdrawCountryName,
    required String withdrawCurrencyCode,
    required String withdrawWayName,
    @JsonKey(name: 'createTime')
    @EpochDateTimeConverter()
    required DateTime createdDate,
    @JsonKey(name: 'completeTime')
    @EpochDateTimeConverter()
    DateTime? completedDate,
  }) = _ThunesOrder;

  factory ThunesOrder.fromJson(Map<String, dynamic> json) =>
      _$ThunesOrderFromJson(json);

  Map get credit => convert.jsonDecode(creditInfo);
  Map get payee => convert.jsonDecode(receiverInfo);
  Map get payer => convert.jsonDecode(payerInfo);

  String get payeeFullName => makeFullName(payee.firstName, payee.lastName);
  String get countryCurrency =>
      '${withdrawCountryName ?? ""} | $withdrawCurrencyCode';
  String get wayAndName => '$withdrawWayName | $payeeFullName';

  Color get statusColor => switch (status) {
    'refunded' => AppColors.green,
    'init' ||
    'wait_pay' ||
    'paying' ||
    'wait_withdraw' ||
    'withdrawing' => AppColors.orange,
    _ => AppColors.grey77,
  };
  Color get amountColor => switch (status) {
    'refunded' => AppColors.green,
    'init' ||
    'wait_pay' ||
    'paying' ||
    'wait_withdraw' ||
    'withdrawing' => AppColors.orange,
    _ => AppColors.red,
  };
  String get amountPrefix => switch (status) {
    'refunded' => '+',
    _ => '-',
  };

  // implement IOrderDetailView
  @override
  Widget? buildTitle() {
    return Column(
      children: [
        Image.asset('assets/thunes_order.png'),
        const SizedBox(height: 2),
        Text(t.thunes.self),
        Text.rich(
          TextSpan(
            text: '$amountPrefix$payAmount',
            style: TextStyle(
              color: amountColor,
              fontSize: 32,
              fontWeight: FontWeight.w600,
            ),
            children: [
              const WidgetSpan(child: SizedBox(width: 4)),
              const TextSpan(
                text: thunesFiatCurrencyCode,
                style: TextStyle(color: AppColors.text2, fontSize: 16),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  List<OrderDetailItem>? detailItems() {
    return [
      OrderDetailItem(t.costOfLiving.taskType, t.thunes.self),
      OrderDetailItem(t.bill.status, statusStr),
      OrderDetailItem(t.bill.bizNo, id, copyText: id),
      OrderDetailItem(t.thunes.billId, billCode, copyText: id),
      OrderDetailItem(t.thunes.bankAcount, credit.creditCardNumber ?? '--'),
      OrderDetailItem(t.thunes.bankOrWallet, withdrawWayName),
      OrderDetailItem(t.thunes.payCurrency, thunesFiatCurrencyCode),
      OrderDetailItem(t.thunes.payAmount, payAmount),
      OrderDetailItem(t.thunes.fee, feeAmount),
      OrderDetailItem(t.thunes.arrivalCurrency, withdrawCountryCode),
      OrderDetailItem(t.thunes.arrivalAmount, withdrawAmount),
      OrderDetailItem(t.thunes.receiver, payee.fullName),
      OrderDetailItem(t.thunes.payer, payer.fullName),
      OrderDetailItem(t.thunes.orderedDate, createdDate.ymdhm),
      OrderDetailItem(t.thunes.completedDate, completedDate?.ymdhm ?? '--'),
    ];
  }
}
