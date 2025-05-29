import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/pages/country_picker.dart';
import 'package:sunpay/providers/locale.dart';

import '../models/order.dart' show Order;
import '../models/paginations.dart';
import '../models/product.dart';
import '../models/user.dart';
import 'dio.dart';

part 'apis.g.dart';

@riverpod
Future<String> apiSignup(
  Ref ref, {
  required String countryCode,
  required String phoneNumber,
  required String verificationCode,
  String? invitationCode,
}) async {
  // final dio = ref.watch(dioProvider);
  // final response = await dio.post(
  //   '/entrance/register',
  //   data: {
  //     'mobileArea': countryCode,
  //     'mobileNo': phoneNumber,
  //     'verifyCode': verificationCode,
  //     'invitationCode': invitationCode,
  //   },
  // );
  // final data = response.data['data'];
  // return data['token'];
  await Future.delayed(const Duration(seconds: 2));
  return 'AccessToken666';
}

@riverpod
Future<String> apiLogin(
  Ref ref, {
  required String countryCode,
  required String phoneNumber,
  required String verificationCode,
}) async {
  // final dio = ref.watch(dioProvider);
  // final response = await dio.post(
  //   '/entrance/login',
  //   data: {
  //     'mobileArea': countryCode,
  //     'mobileNo': phoneNumber,
  //     'verifyCode': verificationCode,
  //   },
  // );
  // final data = response.data['data'];
  // return data['token'];
  await Future.delayed(const Duration(seconds: 2));
  return 'AccessToken666';
}

@riverpod
Future<User> apiGetMe(Ref ref) async {
  // final dio = ref.watch(dioProvider);
  // final response = await dio.get('/users/1');
  // final data = response.data;
  // return User.fromJson(data);
  return User.dong;
}

@riverpod
Future<Pagination<Product>> apiGetProductPagination(
  Ref ref, {
  required int pageNumber,
  required int pageSize,
}) async {
  final dio = ref.watch(dioProvider);
  final limit = pageSize;
  final skip = (pageNumber - 1) * pageSize;
  final response = await dio.get(
    '/products',
    queryParameters: {'limit': limit, 'skip': skip},
  );
  return Pagination<Product>.fromJson(
    response.data,
    (json) => Product.fromJson(json as Map<String, dynamic>),
    'products',
  );
}

@riverpod
Future<Pagination<Order>> apiGetOrderPagination(
  Ref ref, {
  required int pageNumber,
  required int pageSize,
}) async {
  final dio = ref.watch(dioProvider);
  final limit = pageSize;
  final skip = (pageNumber - 1) * pageSize;
  final response = await dio.get(
    '/products',
    queryParameters: {'limit': limit, 'skip': skip},
  );
  return Pagination<Order>.fromJson(
    response.data,
    (json) => Order.fromJson(json as Map<String, dynamic>),
    'products',
  );
}

@riverpod
Future<List<CountryCode>> apiGetCountryList(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get('/pub/countryList');
  final data = response.data['data'] as List;
  return data.map((e) => CountryCode.from(e)).toList();
}

@riverpod
Future<String> fetchBalance(Ref ref, String coin) async {
  await Future.delayed(const Duration(seconds: 3));
  return '10000';
}