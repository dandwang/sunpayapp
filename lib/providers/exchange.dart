
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/models/coin.dart';

part 'exchange.g.dart';

@riverpod
class ExchangeInCoin extends _$ExchangeInCoin {
  @override
  Coin? build() {
    return null;
  }

  void set(Coin coin) {
    state = coin;
  }
}

@riverpod
class ExchangeOutCoin extends _$ExchangeOutCoin {
  @override
  Coin? build() {
    return null;
  }

  void set(Coin coin) {
    state = coin;
  }
}