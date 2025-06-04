import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:jiffy/jiffy.dart';

import '../common/json_converters.dart';

part 'bill.freezed.dart';
part 'bill.g.dart';

@freezed
abstract class DailyBill with _$DailyBill {
  const DailyBill._();

  factory DailyBill({required DateTime date, required List<BillItem> items}) =
      _DailyBill;

  factory DailyBill.fromJson(Map<String, dynamic> json) =>
      _$DailyBillFromJson(json);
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
    @JsonKey(name: 'currencyCode') required String symbol,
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

  String get description => status;
}

List<DailyBill> makeDailyBillList(List<BillItem> billItems) {
  List<DailyBill> dailyBills = [];
  String? groupTime;
  List<BillItem> groupItems = [];
  for (var item in billItems) {
    if (item.groupTime != groupTime) {
      final date = Jiffy.parse(item.groupTime).dateTime;
      dailyBills.add(DailyBill(date: date, items: groupItems));
      groupItems.clear();
      groupTime = item.groupTime;
    }
    groupItems.add(item);
  }
  if (groupItems.isNotEmpty) {
    // remaining
    final date = Jiffy.parse(groupTime!).dateTime;
    dailyBills.add(DailyBill(date: date, items: groupItems));
  }
  return dailyBills;
}
