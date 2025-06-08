import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunpay/extensions/string.dart';

part 'user.freezed.dart';
part 'user.g.dart';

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
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  static const noAccount = '000 000 000';
  static const dummy = User(
    id: '',
    xoneId: '',
    countryCode: '',
    phoneNumber: '',
    nickname: '匿名用户',
    avatar: '',
  );
  
  bool get isRegistered => id.isNotEmpty;

  String get countryPhoneNumber {
    return '+$countryCode $phoneNumber';
  }

  String get desensitizedPhoneNumber {
    return '+$countryCode ${phoneNumber.desensitizedPhoneNumber}';
  }
}
