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
