import 'package:sunpay/i18n/strings.g.dart';

enum KycStatus {
  /// 未认证
  none,
  /// 审核
  audit,
  /// 成功
  succeed,
  /// 失败
  failed;

  String get label {
    return switch (this) {
      none => t.kyc.status.none,
      audit => t.kyc.status.audit,
      succeed => t.kyc.status.succeed,
      _ => t.kyc.status.failed,
    };
  }
}

enum KycCardType {
  id,
  passport;

  String get label {
    return switch (this) {
      id => '身份证',
      _ => '护照'
    };
  }
}

KycStatus _fromValue(int value) {
  return switch (value) {
    0 => KycStatus.audit,
    1 => KycStatus.succeed,
    2 => KycStatus.failed,
    _ => KycStatus.none,
  };
}

/// 实名认证资料
class KycData {
  KycData({
    this.firstName,
    this.lastName,
    this.cardType,
    this.cardNunber,
    this.rearImage,
    this.frontImage,
    this.status,
  });

  factory KycData.from(Map object) {
    return KycData(
      firstName: object['firstName'],
      lastName: object['lastName'],
      cardType: object['type'] == 1 ? KycCardType.passport : KycCardType.id,
      cardNunber: object['idNumber'],
      frontImage: object['frontImage'],
      rearImage: object['reverseImage'],
      status: _fromValue(object['status']),
    );
  }

  /// 姓氏
  final String? firstName;

  /// 名字
  final String? lastName;

  /// 证件类型
  final KycCardType? cardType;

  /// 证件号码
  final String? cardNunber;

  final String? frontImage;
  final String? rearImage;
  final KycStatus? status;
  List<String?>? get images => [frontImage, rearImage];
  
  Map toJson() {
    if (firstName == null || firstName!.isEmpty) {
      throw '';
    }
    if (lastName == null || lastName!.isEmpty) {
      throw '';
    }
    if (cardType == null) {
      throw '';
    }
    if (cardNunber == null || cardNunber!.isEmpty) {
      throw '';
    }
    if (cardType == KycCardType.passport) {
      if (frontImage == null) {
        throw '';
      }
    } else {
      if (frontImage == null || rearImage == null) {
        throw '';
      }
    }
    return {
      'firstName': firstName,
      'lastName': lastName,
      'type': cardType == KycCardType.id ? 2 : 1,
      'frontImage': frontImage,
      'reverseImage': rearImage,
      'idNumber': cardNunber,
    };
  }
}