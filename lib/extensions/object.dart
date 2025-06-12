import 'package:dio/dio.dart';

import '../i18n/strings.g.dart';

extension ObjectExtension on Object {
  String get errorMessage {
    if (this is DioException) {
      return (this as DioException).message ?? t.error.common.network;
    } else {
      return toString();
    }
  }
}
