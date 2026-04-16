import 'package:pinyin/pinyin.dart';

import '../common/extensions/string.dart';
import '../i18n/strings.g.dart';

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
      id => t.kyc.idCard,
      _ => t.kyc.passport,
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
    this.cardNumber,
    this.rearImage,
    this.frontImage,
    this.handheldImage,
    this.status,
  });

  factory KycData.from(Map? object) {
    if (object == null) {
      return KycData(status: KycStatus.none);
    }
    return KycData(
      firstName: object['firstName'],
      lastName: object['lastName'],
      cardType: object['type'] == 1 ? KycCardType.passport : KycCardType.id,
      cardNumber: object['idNumber'],
      frontImage: object['frontImage'],
      rearImage: object['reverseImage'],
      handheldImage: object['handheldImage'],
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
  final String? cardNumber;

  final String? frontImage;
  final String? rearImage;
  /// 手持证件照
  final String? handheldImage;
  final KycStatus? status;
  late final List<String?>? images = [frontImage, rearImage, handheldImage];

  String? get englishFullName {
    final left = firstName;
    final right = lastName;
    final hasLeft = left?.isNotEmpty ?? false;
    final hasRight = right?.isNotEmpty ?? false;
    String? fullName;
    if (hasLeft) {
      if (hasRight) {
        fullName = '$left $right';
      } else {
        fullName = left;
      }
    } else {
      if (hasRight) {
        fullName = right;
      }
    }
    if (fullName == null) return null;
    return PinyinHelper.getPinyin(fullName, separator: '').wordCapitalized;
  }

  Map toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'type': cardType == KycCardType.id ? 2 : 1,
      'frontImage': frontImage,
      'reverseImage': rearImage,
      'idNumber': cardNumber,
      'handheldImage': handheldImage,
    };
  }
}
