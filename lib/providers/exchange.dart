
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/models/coin.dart';
import 'package:sunpay/models/exchange.dart';
import 'package:sunpay/providers/dio.dart';

part 'exchange.g.dart';

// @riverpod
// Future<List<ExchangeCoin>> getExchangeCoins(Ref ref) async {
//   final dio = ref.read(dioProvider);
//   final response = await dio.post('/exchange/list');
//   return response.data['data']?.map<ExchangeCoin>((e) => ExchangeCoin.from(e)).toList();
// } 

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