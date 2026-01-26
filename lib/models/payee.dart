import 'package:freezed_annotation/freezed_annotation.dart';

import 'coin.dart';

part 'payee.freezed.dart';
part 'payee.g.dart';

@freezed
abstract class Payee with _$Payee {
  const Payee._();

  const factory Payee({
    @JsonKey(name: 'accountInformation') String? account,
    @JsonKey(name: 'bakongAccountID') required String bakongAccount,
    @JsonKey(name: 'acquiringBank') required String bank,
    String? bankIcon,
    required String userId,
    @JsonKey(name: 'transactionCurrency') String? symbol,
    @JsonKey(name: 'transactionAmount') String? amount,
    required String merchantName,
    required String merchantType,
    String? merchantId,
  }) = _Payee;

  factory Payee.fromJson(Map<String, dynamic> json) => _$PayeeFromJson(json);

  String? get displayAccount {
    return switch (merchantType) {
      '29' => account,
      '30' => merchantId,
      _ => null,
    };
  }

  Coin? get coin {
    if (symbol == null) return null;
    return symbol == '840' ? Coin.usd : Coin.khr;
  }
}

@freezed
abstract class Scan2PayCal with _$Scan2PayCal {
  const Scan2PayCal._();

  const factory Scan2PayCal({
    @JsonKey(name: 'balanceSufficient') required bool enough,
    required String payAmount,
    required String payCurrency,
    required String rate,
  }) = _Scan2PayCal;

  factory Scan2PayCal.fromJson(Map<String, dynamic> json) => _$Scan2PayCalFromJson(json);
}