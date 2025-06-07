
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/models/exchange.dart';
import 'package:sunpay/providers/dio.dart';

part 'exchange.g.dart';

@riverpod
Future<List<ExchangeCoinPair>> getExchangeCoins(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/exchange/list');
  var pairs = (response.data['data'] as List)
    .map<ExchangeCoinPair>((e) => ExchangeCoinPair.from(e))
    .toList();
  final finalPairs = <ExchangeCoinPair>[];
  for (final pair in pairs) {
    if (pair.enabled) {
      finalPairs.add(pair);
    }
    if (pair.canExchange) {
      finalPairs.add(pair.exchange());
    }
  }
  return finalPairs;
} 

@riverpod
Future<Map> createExchangeOrder(Ref ref, Map options) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/exchange/createOrder', data: options,);
  return response.data['data'];
}

@riverpod
Future<Map> payExchangeOrder(Ref ref, Map options) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/exchange/launch', data: options,);
  return response.data['data'];
}

@riverpod
Future<ExchangePaymentResult> getExchangeOrder(Ref ref, String orderId) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/exchange/record/info', 
    data: { 'bizNo': orderId, },
  );
  return ExchangePaymentResult.from(response.data['data']);
}

@riverpod
class ExchangeInCoin extends _$ExchangeInCoin {
  @override
  ExchangeCoin? build() {
    return null;
  }

  void set(ExchangeCoin coin) {
    state = coin;
  }
}

@riverpod
class ExchangeOutCoin extends _$ExchangeOutCoin {
  @override
  ExchangeCoin? build() {
    return null;
  }

  void set(ExchangeCoin coin) {
    state = coin;
  }
}