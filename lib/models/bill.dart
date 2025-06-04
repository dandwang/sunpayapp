import 'package:freezed_annotation/freezed_annotation.dart';

part 'bill.freezed.dart';
part 'bill.g.dart';

@freezed
abstract class DailyBill with _$DailyBill {
  const DailyBill._();

  factory DailyBill({required List<BillItem> items, DateTime? date}) = _DailyBill;

  factory DailyBill.fromJson(Map<String, dynamic> json) =>
      _$DailyBillFromJson(json);
}

@freezed
abstract class BillItem with _$BillItem {
  const BillItem._();

  factory BillItem({String? title, String? icon}) = _BillItem;

  factory BillItem.fromJson(Map<String, dynamic> json) =>
      _$BillItemFromJson(json);
}
