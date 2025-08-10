import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lanton/i18n/strings.g.dart';
import 'dart:convert' as convert;

import '../common/json_converters.dart';

part 'thunes.freezed.dart';
part 'thunes.g.dart';

@freezed
abstract class ThunesCountryCode with _$ThunesCountryCode {
  const ThunesCountryCode._();

  factory ThunesCountryCode({
    required String countryCode,
    required String countryName,
    String? countryNameCn,
    String? countryNameKm,
    String? countryNameVi,
  }) = _ThunesCountryCode;

  factory ThunesCountryCode.fromJson(Map<String, dynamic> json) =>
      _$ThunesCountryCodeFromJson(json);

  static final china = ThunesCountryCode(
    countryCode: 'CHN',
    countryName: 'China',
    countryNameCn: '中国',
    countryNameKm: 'ចិន',
    countryNameVi: 'Trung Quốc',
  );

  String get code => countryCode;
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
    @JsonKey(name: 'templateCode') required String id,
    required String creditInfo,
    required String payerInfo,
    required String receiverInfo,
    required String withdrawWayName,
  }) = _ThunesContact;

  factory ThunesContact.fromJson(Map<String, dynamic> json) =>
      _$ThunesContactFromJson(json);

  Map get credit => convert.jsonDecode(creditInfo);
  Map get payer => convert.jsonDecode(payerInfo);
  Map get receiver => convert.jsonDecode(receiverInfo);

  String get firstName => receiver['firstname'];
  String get lastName => receiver['lastname'];
  String get idCardNumber => receiver['id_number'];

  String get creditCardNumber => credit['card_number'];

  String get fullName => '$firstName $lastName';
  String get account => '$withdrawWayName $creditCardNumber';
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
abstract class ThunesCurrency with _$ThunesCurrency {
  const ThunesCurrency._();

  factory ThunesCurrency({
    required String currencyCode,
    required String document,
    required List<ThunesCountry> enableCountryList,
  }) = _ThunesCurrency;

  factory ThunesCurrency.fromJson(Map<String, dynamic> json) =>
      _$ThunesCurrencyFromJson(json);
}

@freezed
abstract class ThunesCountry with _$ThunesCountry {
  const ThunesCountry._();

  factory ThunesCountry({
    required String countryCode,
    required String countryName,
    required List<ThunesWithdrawWay> enableTypeList,
  }) = _ThunesCountry;

  factory ThunesCountry.fromJson(Map<String, dynamic> json) =>
      _$ThunesCountryFromJson(json);
}

@freezed
abstract class ThunesWithdrawWay with _$ThunesWithdrawWay {
  const ThunesWithdrawWay._();

  factory ThunesWithdrawWay({
    required String withdrawWayId,
    required String withdrawWayName,
    required ThunesWithdraw detail,
  }) = _ThunesWithdrawWay;

  factory ThunesWithdrawWay.fromJson(Map<String, dynamic> json) =>
      _$ThunesWithdrawWayFromJson(json);
}

@freezed
abstract class ThunesWithdraw with _$ThunesWithdraw {
  const ThunesWithdraw._();

  const factory ThunesWithdraw({
    required String creditInfo,
    required String payerInfo,
    required String receiverInfo,
    required String currencyCode,
    required String countryCode,
    required String countryName,
    required String detailConfigCode,
    required String withdrawWayId,
    required String withdrawWayName,
  }) = _ThunesWithdraw;

  factory ThunesWithdraw.fromJson(Map<String, dynamic> json) =>
      _$ThunesWithdrawFromJson(json);

  static const chinaRmbUnionPay = ThunesWithdraw(
    creditInfo: '',
    payerInfo: '',
    receiverInfo: '',
    currencyCode: 'CNY',
    countryCode: 'CHN',
    countryName: 'China',
    detailConfigCode: '735',
    withdrawWayId: '2067',
    withdrawWayName: 'UnionPay',
  );

  static const fiatCurrencyCode = 'USD';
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
abstract class ThunesOrder with _$ThunesOrder {
  const ThunesOrder._();

  factory ThunesOrder({
    @JsonKey(name: 'withdrawCode') required String id,
    required String creditInfo,
    required String payerInfo,
    required String receiverInfo,
    required String payAmount,
    required String feeAmount,
    required String feeType,
    required String feeValue,
    required String withdrawAmount,
    required String withdrawCountryCode,
    required String withdrawCountryName,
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
}

ThunesCurrency? findThuneCurrency({
  List<ThunesCurrency>? currencies,
  required String currencyCode,
}) {
  for (final currency in currencies ?? []) {
    if (currency.currencyCode == currencyCode) {
      return currency;
    }
  }
  return null;
}

ThunesWithdraw? findThuneWithdraw({
  List<ThunesCurrency>? currencies,
  required String currencyCode,
  required String countryCode,
  required String withdrawWayId,
}) {
  for (final currency in currencies ?? []) {
    if (currency.currencyCode == currencyCode) {
      for (final country in currency.enableCountryList) {
        if (country.countryCode == countryCode) {
          for (final withdrawWay in country.enableTypeList) {
            if (withdrawWay.withdrawWayId == withdrawWayId) {
              return withdrawWay.detail;
            }
          }
        }
      }
    }
  }
  return null;
}
