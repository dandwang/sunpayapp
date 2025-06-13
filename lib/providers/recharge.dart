import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/models/coin.dart';
import 'package:sunpay/models/recharge.dart';
import 'package:sunpay/providers/dio.dart';

part 'recharge.g.dart';

@riverpod
Future<RechargeModel> fetchRechargeConfig(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/recharge/support/config',
    data: {'countryId': '2'},
  );
  return RechargeModel.from(response.data['data']);
}

@riverpod
Future<Map> createRechargeOrder(Ref ref, Map data) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/recharge/order/create', data: data);
  return response.data['data'];
}

@riverpod
Future<void> payRechargeOrder(Ref ref, Map data) async {
  final dio = ref.read(dioProvider);
  await dio.post(
    '/recharge/pay', 
    data: { ...data, 'equipmentId': '1', },
  );
}

@riverpod
Future<RechargeResult> getRechargeOrder(Ref ref, String orderId) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/recharge/detail', 
    data: {'orderNo': orderId,},
  );
  return RechargeResult.from(response.data['data']);
}

@riverpod
class RechargeCoin extends _$RechargeCoin {
  @override
  String? build() {
    return null;
  }

  void set(String coin) {
    state = coin;
  }
}

@riverpod
class SelectedRechargeProduct extends _$SelectedRechargeProduct {
  @override
  RechargeProduct? build() {
    return null;
  }

  void set(RechargeProduct product) {
    state = product;
  }
}