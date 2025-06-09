import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:jiffy/jiffy.dart';
import 'package:sunpay/common/utils/text.dart';
import 'package:sunpay/models/order.dart';
import 'package:sunpay/utils/colors.dart';

import '../common/json_converters.dart';

part 'bill.freezed.dart';
part 'bill.g.dart';

enum TxDirection { ingress, out, inout }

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
abstract class BillItem with _$BillItem implements OrderDetailInterface {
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
    'TRANSFER_IN' => '转入',
    'TRANSFER_OUT' => '转出',
    'EXCHANGE_SUB' => '兑汇',
    _ => '',
  };

  // 0 in, 1 out, 2 inout
  TxDirection get direction => switch (subType) {
    'MOBILE_RECHARGE' || 'TRANSFER_IN' => TxDirection.ingress,
    'TRANSFER_OUT' => TxDirection.out,
    _ => TxDirection.inout,
  };

  @override
  Widget buildHeader() {
    final amountColor = switch (direction) {
      TxDirection.out => AppColors.primary,
      _ => AppColors.text,
    };
    final amountPrefix = switch (direction) {
      TxDirection.out => '-',
      _ => '',
    };
    return Text.rich(
      TextSpan(
        text: '$amountPrefix\$$amount',
        style: makeTextStyle(
          color: amountColor,
          fontSize: 32,
          weight: AppFontWeight.semiBold,
        ),
        children: [
          const WidgetSpan(child: SizedBox(width: 4)),
          TextSpan(
            text: symbol,
            style: makeTextStyle(
              color: AppColors.text2,
              size: AppFontSize.large,
              weight: AppFontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  @override
  List<LabelValue> listTiles() {
    return [
      LabelValue('交易ID', txId),
      LabelValue('交易类型', title),
      LabelValue('交易日期', Jiffy.parseFromDateTime(txDate).yMMMd),
      LabelValue('金额', amount),
    ];
  }
}

List<DailyBill> makeDailyBillList(List<BillItem> billItems) {
  return groupBy(
    billItems,
    (billItem) => billItem.groupTime,
  ).entries.map((e) => DailyBill(day: e.key, items: e.value)).toList();
}
