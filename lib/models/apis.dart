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
    required this.password
  });
  final String telCode;
  final String telNo;
  final String password;

  Map toJson() {
    return {
      'loginPassword': password,
      'mobileArea': telCode,
      'mobileNo': telNo,
    };
  }
}

class SignupParams extends SigninParams {
  SignupParams({
    required super.telCode, 
    required super.telNo, 
    required super.password,
    required this.userName,
    required this.verifyCode
  });
  final String userName;
  final String verifyCode;

  factory SignupParams.from(Map object) {
    return SignupParams(
      telCode: object['mobileArea'], 
      telNo: object['mobileNo'], 
      password: object['userLoginPassword'], 
      userName: object['userName'], 
      verifyCode: object['verifyCode']
    );
  }
  
  @override
  Map toJson() {
    return {
      'mobileArea': telCode,
      'mobileNo': telNo,
      'userLoginPassword': password,
      'userName': userName,
      'verifyCode': verifyCode,
    };
  }
}