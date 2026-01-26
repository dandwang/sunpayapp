import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/payee.dart';
import '../models/transfer.dart';
import '../providers/dio.dart';

part 'scan_to_pay.g.dart';

@riverpod
class Scan2PayAmount extends _$Scan2PayAmount {
  @override
  String build(String? initValue) {
    return initValue ?? '';
  }

  void set(String value) {
    state = value;
  }
}

@riverpod
class Scan2PayCoin extends _$Scan2PayCoin {
  @override
  TransferCoin build(TransferCoin initValue) {
    return initValue;
  }

  void setCoin(TransferCoin value) {
    state = value;
  }
}

@riverpod
class Scan2PayBillCoin extends _$Scan2PayBillCoin {
  @override
  TransferCoin build(TransferCoin initValue) {
    return initValue;
  }

  void set(TransferCoin newCoin) {
    state = newCoin;
  }
}

@riverpod
class Scan2PayDebitAmount extends _$Scan2PayDebitAmount {
  @override
  String build() {
    return '';
  }

  void set(String value) {
    state = value;
  }
}

@riverpod
class Scan2PayLessBalance extends _$Scan2PayLessBalance {
  @override
  String? build() {
    return null;
  }

  void set(String value) {
    state = value;
  }
}

/// 支付币种余额是否足够
@riverpod
Future<List<Scan2PayCal>> scan2PayCals(Ref ref, {
  required String receiveCurrency,
  required String receiveAmount,
  required String billCurrency
}) async {
  final data = {
    'payCurrency': billCurrency,
    'receiverAmount': receiveAmount,
	  'receiverCurrency': receiveCurrency,
  };
  final dio = ref.read(dioProvider);
  var response = await dio.post('/mini/bakong/calPayAmount', data: data);
  return response.data['data'].map<Scan2PayCal>((e) => Scan2PayCal.fromJson(e)).toList();
}