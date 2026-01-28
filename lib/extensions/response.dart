import 'package:dio/dio.dart';

extension ResponseExtension on Response {
  dynamic get apiData => data['data'];
}