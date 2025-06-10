import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunpay/extensions/string.dart';

part 'user.freezed.dart';
part 'user.g.dart';

enum UserOperation { deposit, withdraw, transfer, exchange, batchTransfer }

@freezed
abstract class User with _$User {
  const User._();

  const factory User({
    @JsonKey(name: 'userNo') required String id,
    required String xoneId,
    @JsonKey(name: 'accountNo') String? account,
    @JsonKey(name: 'mobileArea') required String countryCode,
    @JsonKey(name: 'mobileNo') required String phoneNumber,
    @JsonKey(name: 'userName') required String nickname,
    String? avatar,
    @JsonKey(name: 'kyc') required int kycLevel,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  static const noAccount = '000 000 000';
  static const dummy = User(
    id: '',
    xoneId: '',
    countryCode: '',
    phoneNumber: '',
    nickname: '',
    avatar: '',
    kycLevel: 0,
  );

  bool get isRegistered => id.isNotEmpty;
  bool get isKYCed => kycLevel > 0;

  String get countryPhoneNumber {
    return '+$countryCode $phoneNumber';
  }

  String get desensitizedPhoneNumber {
    return '+$countryCode ${phoneNumber.desensitizedPhoneNumber}';
  }

  bool canOperate(UserOperation operation, UserPermission permission) {
    return _canOperate(operation, permission.kycPermissions[kycLevel]);
  }

  bool canOperateIfUpgradingKycLevel(
    UserOperation operation,
    UserPermission permission,
  ) {
    for (var i = kycLevel + 1; i < permission.kycPermissions.length; i++) {
      if (_canOperate(operation, permission.kycPermissions[i])) {
        return true;
      }
    }
    return false;
  }

  bool _canOperate(UserOperation operation, KycPermission kycPermission) =>
      switch (operation) {
        UserOperation.deposit => kycPermission.deposit,
        UserOperation.withdraw => kycPermission.withdraw,
        UserOperation.transfer => kycPermission.transfer,
        UserOperation.exchange => kycPermission.exchange,
        UserOperation.batchTransfer => kycPermission.batchTransfer,
      };
}

@freezed
abstract class UserPermission with _$UserPermission {
  const UserPermission._();

  factory UserPermission({
    required bool account,
    @JsonKey(name: 'productUserBakongRecieveOn') required bool bakongIngress,
    @JsonKey(name: 'bakongPaySwitch') required bool bakongEgress,
    @JsonKey(name: 'collection') required bool receive,
    @JsonKey(name: 'funcSwitches') required List<KycPermission> kycPermissions,
  }) = _UserPermission;

  factory UserPermission.fromJson(Map<String, dynamic> json) =>
      _$UserPermissionFromJson(json);
}

@freezed
abstract class KycPermission with _$KycPermission {
  const KycPermission._();

  factory KycPermission({
    @JsonKey(name: 'kyc') required int kycLevel,
    @JsonKey(name: 'depositChain') required bool deposit,
    @JsonKey(name: 'withdrawChain') required bool withdraw,
    required bool transfer,
    required bool exchange,
    @JsonKey(name: 'transferBatch') required bool batchTransfer,
  }) = _KycPermission;

  factory KycPermission.fromJson(Map<String, dynamic> json) =>
      _$KycPermissionFromJson(json);
}
