import 'package:freezed_annotation/freezed_annotation.dart';
import 'dart:convert' as convert;

import '../common/json_converters.dart';

part 'thunes.freezed.dart';
part 'thunes.g.dart';

@freezed
abstract class ThunesLanguagedCountry with _$ThunesLanguagedCountry {
  const ThunesLanguagedCountry._();

  factory ThunesLanguagedCountry({
    required String countryCode,
    required String countryName,
    required String countryNameCn,
    required String countryNameKm,
    required String countryNameVi,
  }) = _ThunesLanguagedCountry;

  factory ThunesLanguagedCountry.fromJson(Map<String, dynamic> json) =>
      _$ThunesLanguagedCountryFromJson(json);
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

  String get fullname => '${receiver['firstname']} ${receiver['lastname']}';

  String get account => '$withdrawWayName ${credit['card_number']}';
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
    required String feeType,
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
    required ThunesWithdrawWayDetail detail,
  }) = _ThunesWithdrawWay;

  factory ThunesWithdrawWay.fromJson(Map<String, dynamic> json) =>
      _$ThunesWithdrawWayFromJson(json);
}

@freezed
abstract class ThunesWithdrawWayDetail with _$ThunesWithdrawWayDetail {
  const ThunesWithdrawWayDetail._();

  factory ThunesWithdrawWayDetail({
    required String currencyCode,
    required String countryCode,
    required String creditInfo,
    required String payerInfo,
    required String receiverInfo,
    required String withdrawWayId,
    required String withdrawWayName,
  }) = _ThunesWithdrawWayDetail;

  factory ThunesWithdrawWayDetail.fromJson(Map<String, dynamic> json) =>
      _$ThunesWithdrawWayDetailFromJson(json);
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
