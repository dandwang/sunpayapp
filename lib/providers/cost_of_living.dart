import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/cost_of_living.dart';
import '../models/payment.dart';
import '../providers/dio.dart';

part 'cost_of_living.g.dart';

enum ColMode { phone, elec, water }

@riverpod
Future<ColDescription> fetchBillsDescription(Ref ref, ColMode mode) async {
  final dio = ref.read(dioProvider);
  final response = switch (mode) {
    ColMode.phone => await dio.post('/recharge/support/desc/config'),
    ColMode.water => await dio.post('/water/support/desc/config'),
    ColMode.elec => await dio.post('/electric/support/desc/config'),
  };
  return ColDescription.from(response.data['data']);
}

@riverpod
Future<List<ColDescription>> lifePaymentList(Ref ref) async {
  final futures = await Future.wait([
    ref.watch(fetchBillsDescriptionProvider(ColMode.phone).future),
    ref.watch(fetchBillsDescriptionProvider(ColMode.elec).future),
    ref.watch(fetchBillsDescriptionProvider(ColMode.water).future),
  ]);
  return futures;
}

@riverpod
class ColSelectedCoin extends _$ColSelectedCoin {
  @override
  String? build({required ColMode mode}) {
    switch (mode) {
      case .phone:
        final country = ref.read(phoneBillSelectedCountryProvider).value!;
        final config = ref.read(getPhoneBillConfigProvider(country.countryId)).value!;
        final coins = config.availableCoins;
        return coins.length == 1 ? coins.first : null;
      case .water:
        final config = ref.read(getWaterBillConfigProvider).value;
        final coins = config?.coins;
        return coins?.length == 1 ? coins!.first : null;
      case .elec:
        final config = ref.read(getElecBillConfigProvider).value;
        final coins = config?.coins;
        return coins?.length == 1 ? coins!.first : null;
    }
  }

  void set(String coin) {
    state = coin;
  }
}

/// >>>>>>>>>>>>>>>>>>>>>> 话费 BEGIN <<<<<<<<<<<<<<<<<<<<<<<<<<<<
@riverpod
Future<List<SupportCountry>> supportCountries(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/recharge/support/countries');
  return (response.data['data'] as List)
    .map((e) => SupportCountry.from(e))
    .toList();
}

@riverpod
Future<PhoneBillConfig> getPhoneBillConfig(Ref ref, String countryId) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/recharge/support/config',
    data: {'countryId': countryId},
  );
  return PhoneBillConfig.from(response.data['data']);
}

@riverpod
Future<Map> createPhoneBillOrder(Ref ref, Map data) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/recharge/order/create', data: data);
  return response.data['data'];
}

@riverpod
Future<void> payPhoneBillOrder(Ref ref, Map data) async {
  final dio = ref.read(dioProvider);
  await dio.post('/recharge/pay', data: {...data, 'equipmentId': '1'});
}

@riverpod
Future<ColBillResult> getPhoneBillOrder(Ref ref, String orderId) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/recharge/detail',
    data: {'orderNo': orderId},
  );
  return ColBillResult.from(response.data['data'], PaymentType.phoneBill);
}

@riverpod
class PhoneBillSelectedCountry extends _$PhoneBillSelectedCountry {
  @override
  Future<SupportCountry> build() async {
    final countries = await ref.watch(supportCountriesProvider.future);
    return countries.first;
  }

  void set(SupportCountry value) {
    state = AsyncValue.data(value);
  }
}

@riverpod
class SelectedPhoneBillProduct extends _$SelectedPhoneBillProduct {
  @override
  PhoneBillProduct? build() {
    return null;
  }

  void set(PhoneBillProduct product) {
    state = product;
  }
}

/// >>>>>>>>>>>>>>>>>>>>>> 话费 END <<<<<<<<<<<<<<<<<<<<<<<<<<<<

/// >>>>>>>>>>>>>>>>>>>>>> 电费 BEGIN <<<<<<<<<<<<<<<<<<<<<<<<<<<<
@riverpod
Future<ElecBillConfig> getElecBillConfig(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/electric/support/config');
  return ElecBillConfig.fromJson(response.data['data']);
}

@riverpod
Future<Map> createElecBillOrder(Ref ref, Map data) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/electric/create', data: data);
  return response.data['data'];
}

@riverpod
Future<Map> payElecBillOrder(Ref ref, Map data) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/electric/pay', data: data);
  return response.data['data'];
}

@riverpod
Future<ColBillResult> getElecBillOrder(Ref ref, String orderId) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/electric/detail',
    data: {'orderNo': orderId},
  );
  return ColBillResult.from(response.data['data'], PaymentType.elecBill);
}

/// >>>>>>>>>>>>>>>>>>>>>> 电费 END <<<<<<<<<<<<<<<<<<<<<<<<<<<<

/// >>>>>>>>>>>>>>>>>>>>>> 水费 BEGIN <<<<<<<<<<<<<<<<<<<<<<<<<<<<
@riverpod
Future<WaterBillConfig> getWaterBillConfig(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/water/support/config');
  return WaterBillConfig.fromJson(response.data['data']);
}

@riverpod
Future<Map> createWaterBillOrder(Ref ref, Map data) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/water/create', data: data);
  return response.data['data'];
}

@riverpod
Future<Map> payWaterBillOrder(Ref ref, Map data) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/water/pay', data: data);
  return response.data['data'];
}

@riverpod
Future<ColBillResult> getWaterBillOrder(Ref ref, String orderId) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/water/detail', data: {'orderNo': orderId});
  return ColBillResult.from(response.data['data'], PaymentType.waterBill);
}
/// >>>>>>>>>>>>>>>>>>>>>> 水费 END <<<<<<<<<<<<<<<<<<<<<<<<<<<<