import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunpay/extensions/string.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
abstract class User with _$User {
  const User._();

  const factory User({
    required int id,
    required String countryCode,
    required String phoneNumber,
    required String nickname,
    required String avatar,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  static const empty = User(
    id: 0,
    countryCode: '',
    phoneNumber: '',
    nickname: '匿名用户',
    avatar: 'https://dummyjson.com/icon/michaelw/60',
  );
  static const dong = User(
    id: 1,
    countryCode: '86',
    phoneNumber: '13901234567',
    nickname: '老董',
    avatar: 'https://dummyjson.com/icon/emilys/60',
  );

  String get countryPhoneNumber {
    return '+$countryCode $phoneNumber';
  }

  String get desensitizedPhoneNumber {
    return '+$countryCode ${phoneNumber.desensitizedPhoneNumber}';
  }
}
