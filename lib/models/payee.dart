import 'package:freezed_annotation/freezed_annotation.dart';

import 'coin.dart';
import './qrcode.dart';

part 'payee.freezed.dart';
part 'payee.g.dart';

/// 扫码结果识别
abstract class Payee {
  Payee({
    this.account,
    this.amount,
    this.symbol,
    this.userId,
    this.bank,
    this.bankIcon,
    this.merchantName,
  });

  /// 二维码类型
  ReceiveQrcodeType get qrcodeType;

  /// 公共字段
  String? account;
  String? amount;
  String? symbol;

  /// [ReceiveQrcodeType.personal] 特有字段
  String? userId;

  /// [ReceiveQrcodeType.bakong] 特有字段
  String? bank;
  String? bankIcon;
  String? merchantName;

  /// 币种
  Coin? get coin {
    return switch (symbol) {
      '840' => Coin.usd,
      '116' => Coin.khr,
      'USD' => Coin.usd,
      'KHR' => Coin.khr,
      _ => null,
    };
  }
}

/// 扫码结果识别为bakong码, 使用该模型
class Lanton2BakongPayee extends Payee {
  @override
  ReceiveQrcodeType get qrcodeType => ReceiveQrcodeType.bakong;

  Lanton2BakongPayee._({
    super.account,
    super.amount,
    super.symbol,
    super.bank,
    super.bankIcon,
    super.merchantName,
  });

  factory Lanton2BakongPayee.fromJson(Map object) {
    return Lanton2BakongPayee._(
      account: object['accountInformation'],
      amount: object['transactionAmount'],
      symbol: object['transactionCurrency'],
      bank: object['acquiringBank'],
      bankIcon: object['bankIcon'],
      merchantName: object['merchantName']
    );
  }
}

/// 扫码结果为lanton内部账号, 使用该模型
class Lanton2LantonPayee extends Payee {
  @override
  ReceiveQrcodeType get qrcodeType => ReceiveQrcodeType.personal;

  Lanton2LantonPayee._({
    super.account,
    super.amount,
    super.symbol,
    super.userId,
  });

  factory Lanton2LantonPayee.fromJson(Map object) {
    return Lanton2LantonPayee._(
      account: object['accountId']?.toString(),
      amount: object['amount'],
      symbol: object['symbol'],
      userId: object['userId']
    );
  }
}

@freezed
abstract class Scan2PayCal with _$Scan2PayCal {
  const Scan2PayCal._();

  const factory Scan2PayCal({
    @JsonKey(name: 'balanceSufficient') required bool enough,
    required String payAmount,
    required String payCurrency,
    required String rate,
  }) = _Scan2PayCal;

  factory Scan2PayCal.fromJson(Map<String, dynamic> json) => _$Scan2PayCalFromJson(json);
}