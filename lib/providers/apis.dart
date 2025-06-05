import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/models/apis.dart';
import 'package:sunpay/models/currency.dart';
import 'package:sunpay/models/customer_service.dart';
import 'package:sunpay/pages/country_picker.dart';
import 'package:sunpay/providers/access_token.dart';

import '../models/advertisement.dart';
import '../models/asset.dart';
import '../models/bill.dart';
import '../models/paginations.dart';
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
  final path =
      params.password != null
          ? '/entrance/login'
          : '/entrance/loginByVerifyCode';
  final response = await dio.post(path, data: params.toJson());
  return response.apiData['token'];
}

@riverpod
Future<User> apiGetMe(Ref ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/user/center/findOne');
  return User.fromJson(response.apiData);
}

@riverpod
Future<List<Asset>> apiGetAssetList(Ref ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post('/currency/assetInfoList');
  final list = response.apiData as List;
  return list.map((e) => Asset.fromJson(e)).toList();
}

@riverpod
Future<Advertisement> apiGetAdvertisement(Ref ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/advertisement/list',
    data: {'pageIndex': 1, 'pageSize': 1, 'type': 2},
  );
  final pagination = Pagination<Advertisement>.fromJson(
    response.apiData,
    (json) => Advertisement.fromJson(json as Map<String, dynamic>),
  );
  return pagination.items[0];
}

@riverpod
Future<Pagination<BillItem>> apiGetBillPagination(
  Ref ref, {
  required int pageNumber,
  required int pageSize,
  String? symbol,
}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/mini/bill/queryBillPage',
    data: {
      'pageIndex': pageNumber,
      'pageSize': pageSize,
      if (symbol != null) 'currency': symbol,
    },
  );
  return Pagination<BillItem>.fromJson(
    response.apiData,
    (json) => BillItem.fromJson(json as Map<String, dynamic>),
  );
}

// @riverpod
// Future<Pagination<Product>> apiGetProductPagination(
//   Ref ref, {
//   required int pageNumber,
//   required int pageSize,
// }) async {
//   final dio = ref.watch(dioProvider);
//   final limit = pageSize;
//   final skip = (pageNumber - 1) * pageSize;
//   final response = await dio.get(
//     '/products',
//     queryParameters: {'limit': limit, 'skip': skip},
//   );
//   return Pagination<Product>.fromJson(
//     response.data,
//     (json) => Product.fromJson(json as Map<String, dynamic>),
//     'products',
//   );
// }

// @riverpod
// Future<Pagination<Order>> apiGetOrderPagination(
//   Ref ref, {
//   required int pageNumber,
//   required int pageSize,
// }) async {
//   final dio = ref.watch(dioProvider);
//   final limit = pageSize;
//   final skip = (pageNumber - 1) * pageSize;
//   final response = await dio.get(
//     '/products',
//     queryParameters: {'limit': limit, 'skip': skip},
//   );
//   return Pagination<Order>.fromJson(
//     response.data,
//     (json) => Order.fromJson(json as Map<String, dynamic>),
//     'products',
//   );
// }

@riverpod
Future<List<CountryCode>> apiGetCountryList(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get('/pub/countryList');
  final data = response.data['data'] as List;
  return data.map<CountryCode>((e) => CountryCode.from(e)).toList();
}

@riverpod
Future<String> apiGetBalance(Ref ref, String coin) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/user/balance', data: {'symbol': coin});
  return response.apiData['balance'];
}

/// 查询用户是否存在
@riverpod
Future<void> apiCheckUserExist(
  Ref ref, {
  required String telCode,
  required String telNo,
}) async {
  final dio = ref.read(dioProvider);
  await dio.post(
    '/entrance/check/exist',
    data: {'mobileArea': telCode, 'mobileNo': telNo},
  );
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
  await dio.post('/entrance/verifyUserName', data: {'userName': userName});
}

/// 重置密码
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

@riverpod
Future<void> apiSetPassword(Ref ref, String password) async {
  final dio = ref.read(dioProvider);
  await dio.post(
    '/user/center/updateLoginPassword',
    data: {'newLoginPassword': password},
  );
}

/// 验证PIN码
@riverpod
Future<void> apiPinCodeVerify(
  Ref ref, {
  String? telCode,
  String? telNo,
  required String code,
}) async {
  final token = ref.read(accessTokenProvider);
  final path =
      (token != null)
          ? '/user/center/checkCommonPinCode'
          : '/password/checkPinCode';
  final options = {
    'payPassword': code,
    if (telCode != null && telCode.isNotEmpty) 'mobileArea': telCode,
    if (telNo != null && telNo.isNotEmpty) 'mobileNo': telNo,
  };
  final dio = ref.read(dioProvider);
  await dio.post(path, data: options);
}

/// 获取所有客服
@riverpod
Future<List<CustomerService>> apiGetCustomerServices(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get('/user/center/getCustomer');
  final data = response.data['data'];
  return data.map<CustomerService>((e) => CustomerService.from(e)).toList();
}

/// 查询账号是否设置过密码
@riverpod
Future<bool> apiCheckPasswordExisted(
  Ref ref, {
  required String telCode,
  required String telNo,
}) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/entrance/check/set/loginPassword',
    data: {'mobileArea': telCode, 'mobileNo': telNo},
  );
  return response.apiData['existLoginPassword'];
}

/// 查询账号是否设置过支付密码
@riverpod
Future<bool> apiCheckPinCodeExisted(Ref ref, String token) async {
  final uniqueDio = ref.read(dioProvider);
  final dio =
      Dio()
        ..options = uniqueDio.options
        ..options.headers['app-token'] = token;
  final response = await dio.get('/user/center/queryUserSetPassword');
  return response.apiData['existPayPassword'];
}

/// 设置用户名与登录密码
@riverpod
Future<void> apiSetNameAndPassword(
  Ref ref, {
  required String userName,
  required String password,
  required String token,
}) async {
  final uniqueDio = ref.read(dioProvider);
  final dio =
      Dio()
        ..options = uniqueDio.options
        ..options.headers['app-token'] = token;
  await dio.post(
    '/user/center/setLoginPassword',
    data: {'userName': userName, 'loginPassword': password},
  );
}

/// 设置PIN码
@riverpod
Future<void> apiSetPinCode(
  Ref ref, {
  required String code,
  required String token,
}) async {
  final uniqueDio = ref.read(dioProvider);
  final dio =
      Dio()
        ..options = uniqueDio.options
        ..options.headers['app-token'] = token;
  await dio.post('/user/center/setPayPassword', data: {'payPassword': code});
}

@riverpod
Future<List<Currency>> apiGetCurrencies(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/currency/list');
  return response.apiData.map<Currency>((e) => Currency.fromJson(e)).toList();
}

extension on Response {
  dynamic get apiData => data['data'];
}

/// 上传文件
@riverpod
Future<String> apiUploadFile(Ref ref, { required File file, Function(int, int)? onProgress}) async {
  final dio = ref.watch(dioProvider);
  final fileName = file.path.substring(file.path.lastIndexOf('/') + 1);
  final formData = FormData.fromMap({
    'file': [await MultipartFile.fromFile(file.path, filename: fileName)]
  });
  final response = await dio.post(
    '/amazonS3/upload',
    data: formData,
    onSendProgress: onProgress,
  );
  return response.data['data']['url'];
}