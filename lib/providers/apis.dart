import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/models/apis.dart';
import 'package:sunpay/models/customer_service.dart';
import 'package:sunpay/pages/country_picker.dart';
import 'package:sunpay/providers/access_token.dart';

import '../models/order.dart' show Order;
import '../models/paginations.dart';
import '../models/product.dart';
import '../models/user.dart';
import 'dio.dart';

part 'apis.g.dart';

@riverpod
Future<String> apiSignup(Ref ref, SignupParams params) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post('/entrance/register', data: params.toJson());
  final data = response.data['data'];
  return data['token'];
}

@riverpod
Future<String> apiLogin(Ref ref, SigninParams params) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post('/entrance/login', data: params.toJson(),);
  final data = response.data['data'];
  return data['token'];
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
Future<String> apiGetBalance(Ref ref, String coin) async {
  await Future.delayed(const Duration(seconds: 3));
  return '10000';
}

/// 查询用户是否存在
@riverpod
Future<void> apiCheckUserExist(Ref ref, {
  required String telCode,
  required String telNo
}) async {
  final dio = ref.read(dioProvider);
  await dio.post('/entrance/check/exist', data: { 'mobileArea': telCode, 'mobileNo': telNo, });
}

/// 获取验证码
@riverpod
Future<void> apiGetSmsCode(Ref ref, Map options) async {
  final dio = ref.read(dioProvider);
  await dio.post('/entrance/sendCode', data: options);
}

/// 验证验证码是否正确
/// 
/// ```
/// options: { 
///   'mobileArea': '',
///   'mobileNo': '',
///   'verifyCode': '',
/// }
/// ```
@riverpod
Future<void> apiVerifySmsCode(Ref ref, Map options) async {
  final dio = ref.read(dioProvider);
  await dio.post('/entrance/verifyCode', data: options);
}

/// 验证用户名是否唯一
@riverpod
Future<void> apiUniqueName(Ref ref, String userName) async {
  final dio = ref.read(dioProvider);
  await dio.post('/entrance/verifyUserName', data: { 'userName': userName, });
}

/// 重制密码
/// 
/// ```
/// options: {
///   "loginPassword": "",
///   "mobileArea": "",
///   "mobileNo": "",
///   "payPassword": ""
/// }
/// ```
@riverpod
Future<void> apiResetPassword(Ref ref, Map options) async {
  final dio = ref.read(dioProvider);
  await dio.post('/password/forgetPassword', data: options);
}

/// 验证PIN码
@riverpod
Future<void> apiPinCodeVerify(Ref ref, {
  String? telCode,
  String? telNo,
  required String code
}) async {
  final token = ref.read(accessTokenProvider);
  final path = (token != null)
    ? '/user/center/checkCommonPinCode'
    : '/password/checkPinCode';
  final options = {
    'payPassword': code,
    if (telCode != null && telCode.isNotEmpty)
      'mobileArea': telCode,
    if (telNo != null && telNo.isNotEmpty)
      'mobileNo': telNo,
  };
  final dio = ref.read(dioProvider);
  await dio.post(path, data: options);
}

/// 获取所有客服
@riverpod
Future<List<CustomerService>> apiGetCustomerServices(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/customer/service/queryList');
  final data = response.data['data'] as List;
  return data.map((e) => CustomerService.from(e)).toList();
}