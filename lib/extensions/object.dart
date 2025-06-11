import 'package:dio/dio.dart';

import '../i18n/strings.g.dart';

extension ObjectExtension on Object {
  String get errorMessage {
    if (this is DioException) {
      if (_dioException.type == DioExceptionType.unknown) {}
      return switch (_dioException.type) {
        DioExceptionType.unknown =>
          _dioException.message ?? t.error.common.network,
        _ => t.error.common.network,
      };
    } else {
      return toString();
    }
  }

  DioException get _dioException => this as DioException;
}
