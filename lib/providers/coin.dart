import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/coin.dart';
import '../utils/logger.dart';

part 'coin.g.dart';

enum SelectedCoinFamilies { general, khqrReceive, billHistory }

@riverpod
class SelectedCoin extends _$SelectedCoin {
  @override
  Coin? build(SelectedCoinFamilies families) {
    logRef(ref, 'SelectedCoinProvider $families');
    return switch (families) {
      SelectedCoinFamilies.khqrReceive => Coin.usd,
      _ => null,
    };
  }

  void set(Coin? value) {
    state = value;
  }
}
