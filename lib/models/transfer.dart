import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../common/regular_expressions.dart';
import '../extensions/date_time.dart';
import '../extensions/text_style.dart';
import '../i18n/strings.g.dart';
import '../models/order.dart';
import '../models/payment.dart';
import '../utils/colors.dart';

part 'transfer.freezed.dart';

part 'transfer.g.dart';

/// lanton 2 lanton来源标记
enum Lanton2LantonFlag {
  /// 内部入口
  inner,

  /// 钱包入口
  wallet,

  /// 扫码入口
  scan,
}

/// 转账用户
class TransferUser {
  TransferUser({
    this.mode,
    required this.id,
    this.name,
    required this.isKyced,
    this.accountId,
    this.currencies,
    this.mobileArea,
    this.mobileNo,
    this.bankName,
  });

  factory TransferUser.from(Map object) {
    String? name;
    if (object['kyc'] != null) {
      name = object['kyc'] == 0
          ? object['nickName'] ?? object['userName']
          : '${object['lastName']}${object['firstName']}';
    } else {
      name = object['nickName'] ?? object['userName'];
      if (name == null) {
        if (object['firstName'] != null) {
          name = '${object['lastName']}${object['firstName']}';
        }
      }
    }
    return TransferUser(
      mode: TransferMode.lantonPay,
      id: object['bizNo'],
      name: name,
      isKyced: object['kyc'] == 1,
      accountId: object['accountNo'],
    );
  }

  factory TransferUser.fromBank(Map object) {
    return TransferUser(
      mode: TransferMode.bakongBank,
      id: object['account'],
      name: object['accountName'],
      isKyced: object['kycStatus'] == 1,
      currencies: object['accountCurrency']?.split(','),
    );
  }

  factory TransferUser.fromWallet(Map object) {
    return TransferUser(
      mode: TransferMode.bakongWallet,
      id: object['accountId'],
      name: object['accountName'],
      isKyced: object['kycStatus'] == 'PARTIAL_KYC',
      mobileArea: object['mobileArea'],
      mobileNo: object['mobile'],
      bankName: object['bankName'],
    );
  }

  TransferUser copyWith({String? id, String? name}) {
    return TransferUser(
      mode: mode,
      id: id ?? this.id,
      name: name ?? this.name,
      isKyced: isKyced,
    );
  }

  final TransferMode? mode;

  final String? name;
  final String id;
  final bool isKyced;

  /// account id (9 digits)
  final String? accountId;

  /// support bakong bank only
  final List<String>? currencies;

  /// spec fields for bakong wallet
  final String? mobileArea;
  final String? mobileNo;
  final String? bankName;

  String get phone => '$mobileArea$mobileNo';
}

class TransferBank {
  TransferBank({required this.id, required this.name, this.icon});

  final String name;
  final String id;
  final String? icon;

  factory TransferBank.bakong(Map object) {
    return TransferBank(
      id: object['institutionAccountId'],
      name: object['institutionName'],
      icon: object['institutionIconUrl'],
    );
  }
}

/// 转账信息
enum TransferMode {
  lantonPay,
  bakongBank,
  bakongWallet;

  String get bizType {
    return switch (this) {
      lantonPay => 'TRANSFER',
      bakongBank => 'TRANSFER_BANK',
      bakongWallet => 'TRANSFER_BAKONG_WALLET',
    };
  }
}

class TransferPreview {
  TransferPreview({
    this.mode = TransferMode.lantonPay,
    required this.user,
    required this.amount,
    required this.coin,
    this.fees,
    this.bank,
    this.remark,
    this.lanton2lantonFlag,
  });

  final TransferMode mode;
  final TransferUser user;
  final String amount;
  final String coin;
  final String? fees;
  final TransferBank? bank;
  final String? remark;

  /// Note: lanton转lanton 标记
  final Lanton2LantonFlag? lanton2lantonFlag;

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
    this.state,
    this.bakongHash,
  }) : super(type: PaymentType.transfer);

  factory TransferPaymentResult.from(Map object) {
    final isBankong = object['type'] == 'BAKONG_TRANSFER';
    return TransferPaymentResult(
      orderId: object['transferCode'],
      amount: object['amount'],
      coin: object['currencyCode'],
      fees: object['feeAmount'],
      payUser: isBankong
          ? object['payerUserCodeNew'] ?? object['payerUserCode']
          : object['payerUserAccount'],
      receiveUser: isBankong
          ? object['receiverUser']
          : object['receiverUserAccount'],
      receiveBank: object['receiverBankName'],
      remark: object['remark'],
      dateTime: DateTime.fromMillisecondsSinceEpoch(
        object['completeTime'] ?? object['createTime'],
      ),
      stateType: object['type'],
      state: object['status'],
      status: PaymentStatus.succeed,
      bakongHash: object['bakongHash'],
    );
  }

  factory TransferPaymentResult.failed(String orderId) {
    return TransferPaymentResult(
      orderId: orderId,
      status: PaymentStatus.failed,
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
  final String? bakongHash;

  String? get stateText {
    if (state == null || stateType == null) {
      return null;
    }
    return t.transfer.state['${stateType}_$state'];
  }

  bool get isBankong => stateType == 'BAKONG_TRANSFER';

  @override
  List<OrderDetailItem> detailItems() {
    return switch (status) {
      PaymentStatus.failed => [
        OrderDetailItem(t.transfer.orderId, orderId, copyText: orderId),
      ],
      _ => [
        OrderDetailItem(t.transfer.orderId, orderId, copyText: orderId),
        if (bakongHash != null)
          OrderDetailItem(t.bill.bakongHash, bakongHash!, copyText: bakongHash),
        if (!isBankong)
          OrderDetailItem(t.transfer.paidAccount, payUser ?? '--'),
        OrderDetailItem(t.transfer.receiveAccount, receiveUser ?? '--'),
        if (isBankong)
          OrderDetailItem(t.transfer.bankName, receiveBank ?? '--'),
        if (fees != null)
          OrderDetailItem(
            t.transfer.amount,
            '${Decimal.parse(amount!) - Decimal.parse(fees!)} $coin',
          )
        else
          OrderDetailItem(t.transfer.amount, '$amount $coin'),
        if (fees != null) OrderDetailItem(t.transfer.fees, '$fees $coin'),
        OrderDetailItem(t.transfer.debitAmount, '$amount $coin'),
        OrderDetailItem(t.transfer.dateTime, dateTime!.ymdhm),
        OrderDetailItem(t.transfer.remark, remark ?? '--'),
      ],
    };
  }

  @override
  Widget? buildHeader() {
    if (status == PaymentStatus.failed) {
      return Text(t.error.common.network, style: const TextStyle().grey8F());
    }
    return Text.rich(
      TextSpan(
        text: '-$amount',
        style: const TextStyle(
          fontSize: 34,
          color: AppColors.red,
          fontWeight: FontWeight.w600,
        ),
        children: [
          TextSpan(text: ' $coin', style: const TextStyle().large().grey8F()),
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
    String? currencyId,
    int? currencyType,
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

      // 1. 先计算出原始的乘积结果
      final result = Decimal.parse(amount) * Decimal.parse(feeValue!);

      // 2. 根据币种保留小数并向上取整 (如果是瑞尔 KHR 保留 0 位，美元或其他保留 2 位)
      final ceiledResult = currencyCode == 'KHR'
          ? result.ceil()
          : ((result * Decimal.fromInt(100)).ceil() / Decimal.fromInt(100))
                .toDecimal();

      return ceiledResult.toString();
    }
    if (outerFeeValue == null) {
      return null;
    }

    /// 1: 固定费用, 2:比例
    if (outerFeeType == 1) {
      return outerFeeValue;
    }

    // 1. 先计算出原始的乘积结果
    final result = Decimal.parse(amount) * Decimal.parse(outerFeeValue!);

    // 2. 根据币种保留小数并向上取整 (如果是瑞尔 KHR 保留 0 位，美元或其他保留 2 位)
    final ceiledResult = currencyCode == 'KHR'
        ? result.ceil()
        : ((result * Decimal.fromInt(100)).ceil() / Decimal.fromInt(100))
              .toDecimal();

    return ceiledResult.toString();
  }

  bool get allowInputDecimalPoint {
    return switch (currencyCode) {
      'KHR' => false,
      _ => true,
    };
  }

  RegExp get regExpForInput {
    final m = switch (currencyCode) {
      'USD' => 2,
      'KHR' => 0,
      _ => 8,
    };
    return regexDigitsLimitedDecimal(13, m);
  }
}

class ScanToPayResult extends PaymentResult {
  ScanToPayResult({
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
    this.state,
  }) : super(type: PaymentType.scanToPay);

  factory ScanToPayResult.from(Map object) {
    final isBankong = object['type'] == 'BAKONG_TRANSFER';
    return ScanToPayResult(
      orderId: object['transferCode'],
      amount: object['amount'],
      coin: object['currencyCode'],
      fees: object['feeAmount'],
      payUser: isBankong
          ? object['payerUserCodeNew'] ?? object['payerUserCode']
          : object['payerUserAccount'],
      receiveUser: isBankong
          ? object['receiverUser']
          : object['receiverUserAccount'],
      receiveBank: object['receiverBankName'],
      remark: object['remark'],
      dateTime: DateTime.fromMillisecondsSinceEpoch(
        object['completeTime'] ?? object['createTime'],
      ),
      stateType: object['type'],
      state: object['status'],
      status: PaymentStatus.succeed,
    );
  }

  factory ScanToPayResult.failed(String orderId) {
    return ScanToPayResult(orderId: orderId, status: PaymentStatus.failed);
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
  List<OrderDetailItem> detailItems() {
    return switch (status) {
      PaymentStatus.failed => [OrderDetailItem(t.transfer.orderId, orderId)],
      _ => [
        OrderDetailItem(t.transfer.orderId, orderId),
        if (!isBankong)
          OrderDetailItem(t.transfer.paidAccount, payUser ?? '--'),
        OrderDetailItem(t.transfer.receiveAccount, receiveUser ?? '--'),
        if (isBankong)
          OrderDetailItem(t.bill.reciprocalCompany, receiveBank ?? '--'),
        if (fees != null)
          OrderDetailItem(
            t.transfer.amount,
            '${Decimal.parse(amount!) - Decimal.parse(fees!)} $coin',
          )
        else
          OrderDetailItem(t.transfer.amount, '$amount $coin'),
        if (fees != null) OrderDetailItem(t.transfer.fees, '$fees $coin'),
        OrderDetailItem(t.transfer.debitAmount, '$amount $coin'),
        OrderDetailItem(t.transfer.dateTime, dateTime!.ymdhm),
        OrderDetailItem(t.transfer.remark, remark ?? '--'),
      ],
    };
  }

  @override
  Widget? buildHeader() {
    if (status == PaymentStatus.failed) {
      return Text(t.error.common.network, style: const TextStyle().grey8F());
    }
    return Text.rich(
      TextSpan(
        text: '-$amount',
        style: const TextStyle(
          fontSize: 34,
          color: AppColors.red,
          fontWeight: FontWeight.w600,
        ),
        children: [
          TextSpan(text: ' $coin', style: const TextStyle().large().grey8F()),
        ],
      ),
    );
  }
}
