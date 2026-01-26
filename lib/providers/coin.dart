import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/coin.dart';
import '../utils/logger.dart';

part 'coin.g.dart';

enum SelectedCoinClan { receiveQrcode, sheet }

@riverpod
class SelectedCoin extends _$SelectedCoin {
  /// Note: 为了区分默认币种和设置的币种, 根据[SelectedCoinClan]初始化币种不同.
  @override
  Coin? build(SelectedCoinClan clan) {
    logRef(ref, 'SelectedCoinProvider $clan');
    return switch (clan) {
      SelectedCoinClan.receiveQrcode => null,
      SelectedCoinClan.sheet => ref.read(
        selectedCoinProvider(SelectedCoinClan.receiveQrcode),
      ) ?? Coin.khr,
    };
  }

  void set(Coin? value) {
    state = value;
  }
}
