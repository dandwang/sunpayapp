
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';
import 'package:sunpay/extensions/date_time.dart';
import 'package:sunpay/extensions/text_style.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/models/order.dart';
import 'package:sunpay/models/payment.dart';
import 'package:sunpay/utils/colors.dart';

part 'transfer.freezed.dart';
part 'transfer.g.dart';

/// 转账用户
class TransferUser {
  TransferUser({
    required this.id,
    this.name,
    required this.isKyced
  });

  factory TransferUser.from(Map object) {
    return TransferUser(
      id: object['bizNo'],
      name: object['kyc'] == 0 
        ? (object['nickName'] ?? object['userName'])
        : '${object['firstName']}${object['lastName']}',
      isKyced: object['kyc'] == 1
    );
  }

  TransferUser copyWith({
    String? id,
    String? name,
  }) {
    return TransferUser(
      id: id ?? this.id,
      name: name ?? this.name,
      isKyced: isKyced
    );
  }

  final String? name;
  final String id;
  final bool isKyced;
}

class TransferBank {
  TransferBank({
    required this.id,
    required this.name,
    this.icon
  });

  final String name;
  final String id;
  final String? icon;

  factory TransferBank.bakong(Map object) {
    return TransferBank(
      id: object['institutionAccountShortCode'], 
      name: object['institutionName'],
      icon: object['institutionIconUrl']
    );
  }
}

/// 转账信息
enum TransferMode {
  sunpay,
  bakongBank,
  bakongWallet,
}
class TransferPreview {
  TransferPreview({
    this.mode = TransferMode.sunpay,
    required this.user,
    required this.amount,
    required this.coin,
    this.fees,
    this.bank,
    this.remark
  });

  final TransferMode mode;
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
    this.receiveUser,
    this.receiveBank,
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
      payUser: object['payerUserCodeNew'] ?? object['payerUserCode'],
      receiveUser: object['receiverUser'],
      receiveBank: object['receiverBankName'],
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
  final String? receiveUser;
  final String? receiveBank;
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

  bool get isBankong => stateType == 'BAKONG_TRANSFER';

  @override
  List<LabelValue> listTiles() {
    return switch (status) {
      PaymentStatus.failed => [
        LabelValue(t.transfer.orderId, orderId),
      ],
      _ => [
        LabelValue(t.transfer.orderId, orderId),
        LabelValue(t.transfer.paidAccount, payUser ?? '--'),
        if (isBankong)
          LabelValue(t.transfer.receiveAccount, receiveBank ?? '--'),
        if (isBankong)
          LabelValue(t.transfer.receiveAccount, receiveUser ?? '--'),
        if (fees != null)
          LabelValue(t.transfer.amount, '${Decimal.parse(amount!) - Decimal.parse(fees!)} $coin')
        else
          LabelValue(t.transfer.amount, '$amount $coin'),
        if (fees != null)
          LabelValue(t.transfer.fees, '$fees $coin'),
        LabelValue(t.transfer.debitAmount, '$amount $coin'),
        LabelValue(t.transfer.dateTime, dateTime!.formatted(week: false)),
        LabelValue(t.transfer.remark, remark ?? '--'),
      ],
    };
  }

  @override
  Widget buildHeader() {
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

@freezed
abstract class TransferCoin with _$TransferCoin {
  const TransferCoin._();

  factory TransferCoin({
    required String currencyCode,
    required String currencyId,
    required int currencyType,
    int? feeType,
    String? feeValue,
    String? transferMax,
    String? transferMin,
    int? outerFeeType,
    String? outerFeeValue,
    String? outerTransferMax,
    String? outerTransferMin,
  }) = _TransferCoin;

  factory TransferCoin.fromJson(Map<String, dynamic> json) =>
      _$TransferCoinFromJson(json);

  /// 手续费
  /// 
  /// [userType] 1:内部用户, 2:外部用户
  String? fees(int userType, String amount) {
    if (userType == 1) {
      if (feeValue == null) {
        return null;
      }
      /// 1: 固定费用, 2:比例
      if (feeType == 1) {
        return feeValue;
      }
      return (Decimal.parse(amount) * Decimal.parse(feeValue!)).toString();
    }
    if (outerFeeValue == null) {
        return null;
      }
    /// 1: 固定费用, 2:比例
    if (outerFeeType == 1) {
      return outerFeeValue;
    }
    return (Decimal.parse(amount) * Decimal.parse(outerFeeValue!)).toString();
  }
}