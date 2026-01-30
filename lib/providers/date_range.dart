import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/date_range.dart' as model;

part 'date_range.g.dart';


enum DateRangeClan {
  billHistory,
  exportBills,
  depositHistory,
  receiveHistory,
  withdrawHistory,
  huioneWithdrawHistory,
  transferHistory,
  exchangeHistory,
  productOrderHistory,
  multipleSignaturesList,
  multipleSignaturesHistory,
}

@riverpod
class DateRange extends _$DateRange {
  @override
  model.DateRange build(DateRangeClan clan) {
    return model.DateRangeAll();
  }

  void set(model.DateRange value) {
    state = value;
  }
}
