import 'package:dio/dio.dart';

extension ObjectExtension on Object {
  String? get errorMessage {
    if (this is DioException) {
      return (this as DioException).message;
    } else {
      return toString();
    }
  }
}
