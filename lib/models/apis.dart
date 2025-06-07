import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'apis.freezed.dart';
part 'apis.g.dart';

@Freezed(genericArgumentFactories: true)
abstract class APIResponse<T> with _$APIResponse<T> {
  const APIResponse._();

  const factory APIResponse({
    T? data,
    required String code,
    required String msg,
    required bool success,
  }) = _APIResponse;

  factory APIResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT,
  ) =>
      _$APIResponseFromJson(json, fromJsonT);
}

class APIException extends DioException {
  APIException({required super.requestOptions, super.message});

  @override
  String toString() {
    return message ?? '';
  }
}

class SigninParams {
  SigninParams({
    required this.telCode,
    required this.telNo,
    this.password,
    this.smsCode
  });
  final String telCode;
  final String telNo;
  final String? password;
  final String? smsCode;

  Map toJson() {
    return {
      if (password != null)
        'loginPassword': password,
      if (smsCode != null)
        'verifyCode': smsCode,
      'mobileArea': telCode,
      'mobileNo': telNo,
    };
  }
}

class SignupParams extends SigninParams {
  SignupParams({
    required super.telCode, 
    required super.telNo,
    super.password,
    super.smsCode
  });
}

class UserSecurity {
  UserSecurity({
    this.existLoginPassword = false,
    this.existPayPassword = false
  });

  factory UserSecurity.from(Map object) {
    return UserSecurity(
      existLoginPassword: object['existLoginPassword'],
      existPayPassword: object['existPayPassword']
    );
  }

  final bool existLoginPassword;
  final bool existPayPassword;
}