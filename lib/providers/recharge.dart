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
    data: {'countryId': '1'},
  );
  return RechargeModel.from(response.data['data']);
}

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