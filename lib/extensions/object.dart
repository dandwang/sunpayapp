import 'package:dio/dio.dart';

extension ObjectExtension on Object {
  String get errorMessage =>
      (this is DioException)
          ? ((this as DioException).message ?? '网络错误')
          : toString();
}
