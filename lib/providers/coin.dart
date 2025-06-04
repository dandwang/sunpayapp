import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/coin.dart';
import '../utils/logger.dart';

part 'coin.g.dart';

enum SelectedCoinClan { general, khqrReceive, billHistory }

@riverpod
class SelectedCoin extends _$SelectedCoin {
  @override
  Coin? build(SelectedCoinClan clan) {
    logRef(ref, 'SelectedCoinProvider $clan');
    return switch (clan) {
      SelectedCoinClan.khqrReceive => Coin.usd,
      _ => null,
    };
  }

  void set(Coin? value) {
    state = value;
  }
}
