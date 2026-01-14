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
