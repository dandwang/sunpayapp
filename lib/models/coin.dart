import 'package:freezed_annotation/freezed_annotation.dart';

part 'coin.freezed.dart';
part 'coin.g.dart';

@freezed
abstract class Coin with _$Coin {
  const Coin._();

  factory Coin({String? code, String? icon}) = _Coin;

  factory Coin.fromJson(Map<String, dynamic> json) => _$CoinFromJson(json);

  static final usd = Coin(code: 'USD', icon: 'assets/coin_usd.png');

  static final khr = Coin(code: 'KHR', icon: 'assets/coin_khr.png');

  static final allCoins = [Coin.usd, Coin.khr];
}
