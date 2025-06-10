import 'package:dio/dio.dart';

import '../i18n/strings.g.dart';

extension ObjectExtension on Object {
  String get errorMessage =>
      (this is DioException)
          ? ((this as DioException).message ?? t.error.common.network)
          : toString();
}
