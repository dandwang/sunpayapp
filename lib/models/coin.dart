import 'package:freezed_annotation/freezed_annotation.dart';

import '../common/json_converters.dart';
import '../common/regular_expressions.dart';

part 'coin.freezed.dart';
part 'coin.g.dart';

@freezed
abstract class Coin with _$Coin {
  const Coin._();

  factory Coin({
    @JsonKey(name: 'currency') required String symbol,
    String? liveRate,
    int? calculateDecimals,
    @BoolConverter()
    required bool valid, // 是否启用
    @BoolConverter()
    required bool showStatus, // 是否展示
    int? displayDecimals,
    @JsonKey(name: 'pic') String? icon,
  }) = _Coin;

  factory Coin.fromJson(Map<String, dynamic> json) => _$CoinFromJson(json);

  static final usd = Coin(
    symbol: 'USD',
    displayDecimals: 2,
    icon: 'assets/coin_usd.png',
    valid: true,
    showStatus: true,
  );
  static final khr = Coin(
    symbol: 'KHR',
    displayDecimals: 0,
    icon: 'assets/coin_khr.png',
    valid: true,
    showStatus: true,
  );
  static final receiveCoins = [Coin.usd, Coin.khr];
  static final paymentCoins = [Coin.khr, Coin.usd];

  //limit by our server
  static const maxIntegerDigits = 13;

  RegExp? get regExpForInput =>
      displayDecimals != null
          ? regexDigitsLimitedDecimal(maxIntegerDigits, displayDecimals!)
          : null;
  bool get allowInputDecimalPoint =>
      displayDecimals == null || displayDecimals! > 0;
}
