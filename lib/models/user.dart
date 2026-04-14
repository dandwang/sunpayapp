import 'package:freezed_annotation/freezed_annotation.dart';

import '../extensions/string.dart';

part 'user.freezed.dart';
part 'user.g.dart';

enum UserOperation {
  exchange,
  transfer,
  transferBakongBank,
  transferBakongWallet,
  thunesWithdraw,
}

@freezed
abstract class User with _$User {
  const User._();

  const factory User({
    required String xoneId,
    @JsonKey(name: 'accountNo') String? account,
    @JsonKey(name: 'mobileArea') required String countryCode,
    @JsonKey(name: 'mobileNo') required String phoneNumber,
    @JsonKey(name: 'userName') required String nickname,
    String? avatar,
    @JsonKey(name: 'kyc') required int kycLevel,
    @JsonKey(defaultValue: 0) required int vipLevel,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  static const noAccount = '000 000 000';
  static const dummy = User(
    xoneId: '',
    account: '000000000',
    countryCode: '',
    phoneNumber: '',
    nickname: '',
    avatar: '',
    kycLevel: 0,
    vipLevel: 0
  );

  bool get isReviewer {
    return countryCode == '855' && phoneNumber == '15410888';
  }

  bool get isRegisteredUser => xoneId.isNotEmpty;
  bool get isKYCed => kycLevel > 0;

  String get displayedAccount => account?.displayedAccount ?? noAccount;

  String get countryPhoneNumber {
    return '+$countryCode $phoneNumber';
  }

  String get desensitizedPhoneNumber {
    return '+$countryCode ${phoneNumber.desensitizedPhoneNumber}';
  }

  bool canOperate(UserOperation operation, Permissions permission) =>
      _canOperate(operation, permission.kycPermissions[kycLevel]);

  bool canOperateIfUpgradingKycLevel(
    UserOperation operation,
    Permissions permission,
  ) {
    for (var i = kycLevel + 1; i < permission.kycPermissions.length; i++) {
      if (_canOperate(operation, permission.kycPermissions[i])) {
        return true;
      }
    }
    return false;
  }

  bool _canOperate(
    UserOperation operation,
    KycPermission kycPermission,
  ) => switch (operation) {
    UserOperation.exchange => kycPermission.exchange,
    UserOperation.transfer => kycPermission.transfer,
    UserOperation.transferBakongBank => kycPermission.transferBakongBank,
    UserOperation.transferBakongWallet => kycPermission.transferBakongWallet,
    UserOperation.thunesWithdraw => kycPermission.thunesWithdraw,
  };
}

@freezed
abstract class Permissions with _$Permissions {
  const Permissions._();

  factory Permissions({
    @JsonKey(name: 'productUserBakongRecieveOn') required bool bakongIngress,
    @JsonKey(name: 'bakongPaySwitch') required bool bakongEgress,
    @JsonKey(name: 'collection') required bool receive,
    @JsonKey(name: 'funcSwitches') required List<KycPermission> kycPermissions,
  }) = _Permissions;

  factory Permissions.fromJson(Map<String, dynamic> json) =>
      _$PermissionsFromJson(json);
}

@freezed
abstract class KycPermission with _$KycPermission {
  const KycPermission._();

  factory KycPermission({
    @JsonKey(name: 'kyc') required int kycLevel,
    required bool exchange,
    required bool transfer,
    @JsonKey(name: 'transferBank') required bool transferBakongBank,
    @JsonKey(name: 'transferBakongWallet') required bool transferBakongWallet,
    @JsonKey(name: 'withdrawThunes') required bool thunesWithdraw,
  }) = _KycPermission;

  factory KycPermission.fromJson(Map<String, dynamic> json) =>
      _$KycPermissionFromJson(json);
}
