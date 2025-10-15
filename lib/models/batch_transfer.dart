 import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lanton/common/json_converters.dart';
import 'package:lanton/extensions/text_style.dart';
import 'package:lanton/i18n/strings.g.dart';
import 'package:lanton/utils/colors.dart';

import './payment.dart';
import './order.dart';
import './bill.dart';

part 'batch_transfer.freezed.dart';
part 'batch_transfer.g.dart';

class BatchTransferResult extends PaymentResult {
  BatchTransferResult({
    required super.orderId, 
    required super.status, 
    this.data,
  }): super(type: PaymentType.batchTransfer);

  factory BatchTransferResult.succeed(String orderId, Map<String, dynamic> json) {
    return BatchTransferResult(
      orderId: orderId, 
      status: PaymentStatus.succeed,
      data: BatchTransferDetail.fromJson(json),
    );
  }

  factory BatchTransferResult.failed(String orderId) {
    return BatchTransferResult(orderId: orderId, status: PaymentStatus.failed);
  }

  final BatchTransferDetail? data;
  Bill? get billData => data != null ? Bill.fromJson(data!.toBillJson()) : null;

  @override
  Widget? buildHeader() {
    if (status == PaymentStatus.failed) {
      return Text(
        t.error.common.network,
        style: const TextStyle().grey8F(),
      );
    }
    return SizedBox(
      height: 42,
      child: Row(
        spacing: 5,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '-${data!.amount}',
            style: const TextStyle(
              fontSize: 34,
              color: AppColors.red,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(data!.currencyCode, style: const TextStyle().large().grey8F()),
        ],
      ),
    );
  }

  @override
  List<OrderDetailItem>? detailItems() {
    return switch (status) {
      PaymentStatus.failed => [
        OrderDetailItem(t.transfer.orderId, orderId, copyText: orderId),
      ],
      _ => [
        ...?billData?.detailItems(),
      ]
    };
  }
}

@freezed
sealed class BatchTransferDetail with _$BatchTransferDetail {
  const BatchTransferDetail._();
  factory BatchTransferDetail({
    required String amount,
    String? bakongHash,
    required String billCode,
    String? clientSign,
    @EpochDateTimeConverter()
    DateTime? completeTime,
    @EpochDateTimeConverter()
    DateTime? createTime,
    required String currencyCode,
    required int direction,
    required String feeAmount,
    String? payerUserAccount,
    String? payerUserCode,
    String? payerUserPhone,
    String? remark,
    required String status,
    required int successNumber,
    required String totalAmount,
    required String transferCode,
    required int transferPeopleNumber,
    required String transferTotalAmount,
    required String type,
  }) = _BatchTransferDetail;

  factory BatchTransferDetail.fromJson(Map<String, dynamic> json) => _$BatchTransferDetailFromJson(json);

  Map<String, dynamic> toBillJson() {
    return {
      'bizNo': transferCode,
      'transNo': billCode,
      'billStatus': 'bill_batch_transfer_${status.toLowerCase()}',
      'subType': type,
      'amount': amount,
      'currencyCode': currencyCode,
      'bakongHash': bakongHash,
      'groupTime': '',
      'transTime': createTime?.millisecondsSinceEpoch,
      'transCompleteTime': completeTime?.millisecondsSinceEpoch,
      'remark': remark,
      'fee': feeAmount,
      'clientSign': clientSign,
      'successNumber': successNumber,
      'totalAmount': totalAmount,
      'transferPeopleNumber': transferPeopleNumber,
      'transferTotalAmount': transferTotalAmount,
      'direction': direction
    };
  }
}

@freezed
sealed class BatchTransferUser with _$BatchTransferUser {
  const BatchTransferUser._();

  factory BatchTransferUser({
    required String userPhone,
    required String amount,
    required String currencyCode,
    required String status,
    required String type
  }) = _BatchTransferUser;
  factory BatchTransferUser.fromJson(Map<String, dynamic> json) => _$BatchTransferUserFromJson(json);

  String get statusText {
    return t.transfer.state['${type}_$status'] ?? '';
  }
  Color get statusColor {
    final text = '${type}_$status';
    if (text.contains('FAIL')) {
      return Colors.red;
    } else if (text.contains('CANCEL')) {
      return const Color(0xFFBBBBBB);
    }
    return Colors.green;
  }
}