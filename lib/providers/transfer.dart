
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/models/coin.dart';
import 'package:sunpay/models/transfer.dart';
import 'package:sunpay/providers/dio.dart';

part 'transfer.g.dart';

/// 计算手续费
@riverpod
Future<String> transferFee(Ref ref, Map options) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/mini/transfer/calculate', data: options);
  final data = response.data['data'];
  return data['fee'];
}

/// 创建账单
@riverpod
Future<Map> createTransferOrder(Ref ref, Map options) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/mini/transfer/orderCreate', data: options);
  return response.data['data'];
}

/// 支付
@riverpod
Future<Map> payTransferOrder(Ref ref, Map options) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/mini/transfer/orderCreatePay', data: options);
  return response.data['data'];
}

/// 查询账单信息
@riverpod
Future<TransferPaymentResult> getTransferOrder(Ref ref, String orderId) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/mini/transfer/orderInfo', 
    data: { 'transferCode': orderId, },
  );
  return TransferPaymentResult.from(response.data['data']);
}

/// 获取转账配置详情
@riverpod
Future<List<TransferCoin>> getTransferConfig(Ref ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/mini/transfer/getConfigDetail');
  final data = response.data['data']['configDetails'];
  return data.map<TransferCoin>((e) => TransferCoin.fromJson(e)).toList();
}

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
class SelectedSunpayCoin extends _$SelectedSunpayCoin {
  @override
  Future<TransferCoin> build({ String? coin }) async {
    final coins = await ref.watch(getTransferConfigProvider.future);
    return coins.firstWhere(
      (e) => e.currencyCode == coin,
      orElse: () => coins[0]
    );
  }

  void set(TransferCoin value) {
    state = AsyncData(value);
  }
}

@riverpod
class SelectedBakongCoin extends _$SelectedBakongCoin {
  @override
  Coin build(String? coin) {
    if (coin == Coin.khr.symbol) {
      return Coin.khr;
    }
    return Coin.usd;
  }

  void set(Coin value) {
    state = value;
  }
}