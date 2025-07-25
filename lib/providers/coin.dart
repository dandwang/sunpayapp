import 'package:lanton/providers/transfer.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/coin.dart';
import '../utils/logger.dart';

part 'coin.g.dart';

enum SelectedCoinClan { receiveQrcode }

@riverpod
class SelectedCoin extends _$SelectedCoin {
  @override
  Coin? build(SelectedCoinClan clan) {
    logRef(ref, 'SelectedCoinProvider $clan');
    final coins = ref.read(getBakongTransferConfigProvider('TRANSFER_WALLET')).valueOrNull!;
    return Coin(symbol: coins[0].currencyCode);
  }

  void set(Coin? value) {
    state = value;
  }
}
