import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
abstract class User with _$User {
  const User._();

  const factory User({
    required int id,
    required String firstName,
    required String lastName,
    required String image,
    @JsonKey(name: 'ein') required String invitationCode,
  }) = _User;
  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  static const empty = User(
    id: 0,
    firstName: '',
    lastName: '',
    image: '',
    invitationCode: '',
  );
}
