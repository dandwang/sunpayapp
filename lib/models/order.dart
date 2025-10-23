import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'order.freezed.dart';
part 'order.g.dart';

@freezed
abstract class Order with _$Order {
  const Order._();

  const factory Order({
    required int id,
    required String title,
    required String thumbnail,
  }) = _Order;
  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
}

class OrderDetailItem {
  OrderDetailItem(
    this.leftText,
    this.rightText, {
    this.copyText,
    this.rightTextExtra,
  });
  final String leftText;
  final String rightText;
  final String? copyText;
  final String? rightTextExtra;
}

abstract class IOrderDetailView {
  const IOrderDetailView();

  Widget? buildTitle() => null;
  Widget? buildHeader() => null;
  List<OrderDetailItem>? detailItems() => null;
  List<Widget>? buildDetailItemTiles() => null;
}

@freezed
abstract class BakongOrder with _$BakongOrder {
  const BakongOrder._();

  const factory BakongOrder({
    required String status,
    required String bakongNo,
    required String clientSign,
    @JsonKey(name: 'currency') required String symbol,
    required String amount,
    required String feeAmount,
    required String receivedAmount,
    String? receiverAccountNo,
    required String receiverUser,
  }) = _BakongOrder;
  factory BakongOrder.fromJson(Map<String, dynamic> json) =>
      _$BakongOrderFromJson(json);
}

@freezed
abstract class OtcOrder with _$OtcOrder {
  const OtcOrder._();

  const factory OtcOrder({
    @JsonKey(name: 'bizNo') required String id,
    required String appId,
    required String appName,
    required String bizType,
    @JsonKey(name: 'currency') required String symbol,
    required String amount,
    required String clientSign,
  }) = _OtcOrder;
  factory OtcOrder.fromJson(Map<String, dynamic> json) =>
      _$OtcOrderFromJson(json);
}
