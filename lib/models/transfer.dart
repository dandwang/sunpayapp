
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sunpay/extensions/text_style.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/models/payment.dart';
import 'package:sunpay/utils/colors.dart';

/// 转账用户
class TransferUser {
  TransferUser({
    required this.id,
    this.name,
    this.isKyced = true
  });

  final String? name;
  final String id;
  final bool isKyced;
}

class TransferBank {
  TransferBank({
    required this.id,
    required this.name,
  });

  final String name;
  final String id;
}

/// 转账信息
class TransferPreview {
  TransferPreview({
    required this.user,
    required this.amount,
    required this.coin,
    this.fees,
    this.bank,
    this.remark
  });

  final TransferUser user;
  final String amount;
  final String coin;
  final String? fees;
  final TransferBank? bank;
  final String? remark;

  String? get payAmount {
    if (fees == null) {
      return null;
    }
    return (Decimal.parse(amount) + Decimal.parse(fees!)).toString();
  }
}

class TransferPaymentResult extends PaymentResult {
  TransferPaymentResult({
    required super.orderId, 
    required super.status,
    this.amount,
    this.coin,
    this.fees,
    this.payUser,
    this.remark,
    this.dateTime,
    this.stateType,
    this.state
  }): super(type: PaymentType.transfer);

  factory TransferPaymentResult.from(Map object) {
    return TransferPaymentResult(
      orderId: object['transferCode'],
      amount: object['amount'],
      coin: object['currencyCode'],
      fees: object['feeAmount'],
      payUser: object['payerUserAccount'],
      remark: object['remark'],
      dateTime: DateTime.fromMillisecondsSinceEpoch(object['completeTime'] ?? object['createTime']),
      stateType: object['type'],
      state: object['status'],
      status: PaymentStatus.succeed
    );
  }

  factory TransferPaymentResult.failed(String orderId) {
    return TransferPaymentResult(
      orderId: orderId,
      status: PaymentStatus.failed
    );
  }

  final String? coin;
  final String? amount;
  final String? fees;
  final String? payUser;
  final String? remark;
  final DateTime? dateTime;
  final String? stateType;
  final String? state;
  String? get stateText {
    if (state == null || stateType == null) {
      return null;
    }
    return t.transfer.state['${stateType}_$state'];
  }

  @override
  List<LabelValue> lableValues() {
    return switch (status) {
      PaymentStatus.failed => [
        LabelValue(t.transfer.orderId, orderId),
      ],
      _ => [
        LabelValue(t.transfer.orderId, orderId),
        LabelValue(t.transfer.status, stateText ?? '--'),
        LabelValue(t.transfer.dateTime, DateFormat().format(dateTime!)),
        LabelValue(t.transfer.paidAccount, payUser ?? '--'),
        if (fees != null)
          LabelValue(t.transfer.amount, '${Decimal.parse(amount!) - Decimal.parse(fees!)} $coin')
        else
          LabelValue(t.transfer.amount, '$amount $coin'),
        if (fees != null)
          LabelValue(t.transfer.fees, '$fees $coin'),
        LabelValue(t.transfer.debitAmount, '$amount $coin'),
        LabelValue(t.transfer.remark, remark ?? '--'),
      ],
    };
  }

  @override
  Widget get amountView {
    return SizedBox(
      height: 42,
      child: Row(
        spacing: 5,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '-$amount',
            style: const TextStyle(
              fontSize: 34,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            coin!, 
            style: const TextStyle().large().grey8F(),
          ),
        ],
      ),
    );
  }
}