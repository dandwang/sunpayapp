import 'package:freezed_annotation/freezed_annotation.dart';

import '../common/json_converters.dart';

part 'thunes.freezed.dart';
part 'thunes.g.dart';

@freezed
abstract class ThunesContact with _$ThunesContact {
  const ThunesContact._();

  factory ThunesContact({
    required String avatar,
    required String name,
    required String account,
    @EpochDateTimeConverter()
    required DateTime lastTransferDate,
  }) = _ThunesContact;

  factory ThunesContact.fromJson(Map<String, dynamic> json) =>
      _$ThunesContactFromJson(json);
}

@freezed
abstract class ThunesCoinConfig with _$ThunesCoinConfig {
  const ThunesCoinConfig._();

  factory ThunesCoinConfig({
    required String currencyCode,
    required String document,
    required List<ThunesCountryConfig> enableCountryList,
  }) = _ThunesCoinConfig;

  factory ThunesCoinConfig.fromJson(Map<String, dynamic> json) =>
      _$ThunesCoinConfigFromJson(json);
}

@freezed
abstract class ThunesCountryConfig with _$ThunesCountryConfig {
  const ThunesCountryConfig._();

  factory ThunesCountryConfig({
    required String countryCode,
    required String countryName,
    required List<ThunesPaymentConfig> enableTypeList,
  }) = _ThunesCountryConfig;

  factory ThunesCountryConfig.fromJson(Map<String, dynamic> json) =>
      _$ThunesCountryConfigFromJson(json);
}

@freezed
abstract class ThunesPaymentConfig with _$ThunesPaymentConfig {
  const ThunesPaymentConfig._();

  factory ThunesPaymentConfig({
    required String withdrawWayId,
    required String withdrawWayName,
    required ThunesPayment detail
  }) = _ThunesPaymentConfig;

  factory ThunesPaymentConfig.fromJson(Map<String, dynamic> json) =>
      _$ThunesPaymentConfigFromJson(json);
}

@freezed
abstract class ThunesPayment with _$ThunesPayment {
  const ThunesPayment._();

  factory ThunesPayment({
    required String payerInfo,
    required String receiverInfo,
  }) = _ThunesPayment;

  factory ThunesPayment.fromJson(Map<String, dynamic> json) =>
      _$ThunesPaymentFromJson(json);
}