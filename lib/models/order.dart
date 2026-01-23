import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../common/json_converters.dart';
import '../i18n/strings.g.dart';
import '../utils/colors.dart';
import 'payment.dart';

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
abstract class ExternalOrder with _$ExternalOrder {
  const ExternalOrder._();

  const factory ExternalOrder({
    @JsonKey(name: 'bizNo') required String id,
    required String appId,
    required String appName,
    required String bizType,
    @JsonKey(name: 'currency') required String symbol,
    required String amount,
    required String clientSign,
  }) = _ExternalOrder;
  factory ExternalOrder.fromJson(Map<String, dynamic> json) =>
      _$ExternalOrderFromJson(json);
}

@freezed
abstract class ExternalOrderDetail with _$ExternalOrderDetail {
  const ExternalOrderDetail._();

  const factory ExternalOrderDetail({
    required String amount,

    /// OneEx 不一定有billNo
    String? billNo,
    required String bizNo,
    required String currency,
    required String fee,
    String? payAmount,
    String? payMobile,
    String? receive,
    required String oppositeName,
    String? remark,
    @EpochDateTimeConverter() DateTime? createTime,
    @EpochDateTimeConverter() DateTime? completeTime,
    required String status,
  }) = _ExternalOrderDetail;

  String get localizedStatusText =>
      t.bill.statuses['bill_merchant_pay_${status.toLowerCase()}'] ?? '';

  Color get statusColor {
    return switch (status) {
      'PAY_SUCCESS' => Colors.green,
      'RECEVIE_SUCCESS' => Colors.green,
      _ => Colors.red,
    };
  }

  factory ExternalOrderDetail.fromJson(Map<String, dynamic> json) =>
      _$ExternalOrderDetailFromJson(json);
}

class EmbeddedWebPaymentResult extends PaymentResult {
  final String? symbol;
  final String? amount;

  EmbeddedWebPaymentResult({
    required super.orderId,
    required super.status,
    this.symbol,
    this.amount,
  }) : super(type: PaymentType.transfer);

  factory EmbeddedWebPaymentResult.failed(String orderId) {
    return EmbeddedWebPaymentResult(
      orderId: orderId,
      status: PaymentStatus.failed,
    );
  }

  @override
  List<OrderDetailItem> detailItems() {
    return switch (status) {
      PaymentStatus.failed => [OrderDetailItem(t.transfer.orderId, orderId)],
      _ => [
        OrderDetailItem(t.transfer.orderId, orderId),
        OrderDetailItem(t.transfer.status, t.common.success),
        OrderDetailItem(t.bill.paymentAmount, '$amount $symbol'),
      ],
    };
  }

  @override
  Widget? buildTitle() {
    if (status == PaymentStatus.failed) {
      return null;
    }
    return Column(
      children: [
        Image.asset('assets/payment_succeed.png'),
        const SizedBox(height: 10),
        Text(
          t.bill.statuses['bill_payment_success']!,
          style: const TextStyle(fontSize: 20, color: AppColors.text),
        ),
      ],
    );
  }

  @override
  Widget? buildHeader() {
    return Text.rich(
      TextSpan(
        text: '-$amount',
        style: const TextStyle(
          fontSize: 34,
          color: AppColors.red,
          fontWeight: FontWeight.w600,
        ),
        children: [
          TextSpan(
            text: ' $symbol',
            style: const TextStyle(color: AppColors.grey8F, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
