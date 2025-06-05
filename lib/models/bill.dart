import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:jiffy/jiffy.dart';

import '../common/json_converters.dart';

part 'bill.freezed.dart';
part 'bill.g.dart';

enum TxDirection {
  ingress,
  out,
  inout
}

@freezed
abstract class DailyBill with _$DailyBill {
  const DailyBill._();

  factory DailyBill({required String day, required List<BillItem> items}) =
      _DailyBill;

  factory DailyBill.fromJson(Map<String, dynamic> json) =>
      _$DailyBillFromJson(json);

  String get dateDescription => Jiffy.parse(day).yMMMMEEEEd;
}

@freezed
abstract class BillItem with _$BillItem {
  const BillItem._();

  factory BillItem({
    @JsonKey(name: 'bizNo') required String id,
    @JsonKey(name: 'transNo') required String txId,
    @JsonKey(name: 'billStatus') required String status,
    required String subType,
    required String amount,
    String? outAmount,
    @JsonKey(name: 'currencyCode') required String symbol,
    @JsonKey(name: 'outCurrencyCode') String? outSymbol,
    @JsonKey(name: 'outSideAccount') String? outAccount,
    required String groupTime,
    @JsonKey(name: 'transTime')
    @EpochDateTimeConverter()
    required DateTime txDate,
    @JsonKey(name: 'transCompleteTime')
    @EpochDateTimeConverter()
    DateTime? txCompletedDate,
  }) = _BillItem;

  factory BillItem.fromJson(Map<String, dynamic> json) =>
      _$BillItemFromJson(json);

  String get title => switch (subType) {
    'MOBILE_RECHARGE' => '充值',
    'TRANSFER_OUT' => '转出',
    'EXCHANGE_SUB' => '兑汇',
    _ => '',
  };

  // 0 in, 1 out, 2 inout
  TxDirection get direction => switch (subType) {
    'MOBILE_RECHARGE' => TxDirection.ingress,
    'TRANSFER_OUT' => TxDirection.out,
    _ => TxDirection.inout,
  };
}

List<DailyBill> makeDailyBillList(List<BillItem> billItems) {
  return groupBy(
    billItems,
    (billItem) => billItem.groupTime,
  ).entries.map((e) => DailyBill(day: e.key, items: e.value)).toList();
}
