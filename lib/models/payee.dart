import 'package:freezed_annotation/freezed_annotation.dart';

import 'coin.dart';

part 'payee.freezed.dart';
part 'payee.g.dart';

@freezed
abstract class Payee with _$Payee {
  const Payee._();

  const factory Payee({
    @JsonKey(name: 'accountInformation') required String account,
    @JsonKey(name: 'bakongAccountID') required String bakongAccount,
    @JsonKey(name: 'acquiringBank') required String bank,
    required String bankIcon,
    required String userId,
    @JsonKey(name: 'transactionCurrency') String? symbol,
    @JsonKey(name: 'transactionAmount') String? amount,
    required String merchantName,
  }) = _Payee;

  factory Payee.fromJson(Map<String, dynamic> json) => _$PayeeFromJson(json);

  Coin? get coin {
    if (symbol == null) return null;
    return symbol == '840' ? Coin.usd : Coin.khr;
  }
}
