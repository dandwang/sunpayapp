
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/models/coin.dart';
import 'package:sunpay/models/transfer.dart';

part 'transfer.g.dart';

@riverpod
class TransferAccount extends _$TransferAccount {
  @override
  TransferUser? build(String? initialId) {
    if (initialId != null) {
      return TransferUser(id: initialId);
    }
    return null;
  }

  void set(String id) {
    state = TransferUser(id: id, name: state?.name);
  }
}

@riverpod
class TransferAmount extends _$TransferAmount {
  @override
  String? build(String? value) {
    return value;
  }

  void set(String text) {
    state = text;
  }
}

@riverpod
class TransferCoin extends _$TransferCoin {
  @override
  Coin build(String? coin) {
    if (coin == 'USD') {
      return Coin.usd;
    }
    return Coin.khr;
  }

  void set(Coin value) {
    state = value;
  }
}