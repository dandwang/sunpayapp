import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/models/coin.dart';

part 'recharge.g.dart';

@riverpod
class RechargeCoin extends _$RechargeCoin {
  @override
  Coin? build() {
    return null;
  }

  void set(Coin coin) {
    state = coin;
  }
}