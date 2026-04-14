// ignore_for_file: constant_identifier_names

import 'dart:convert' as convert;
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/app_update.dart';
import '../extensions/date_time2.dart';
import '../extensions/generics.dart';
import '../models/advertisement.dart';
import '../models/apis.dart';
import '../models/assets.dart';
import '../models/bakong_link_account_info.dart';
import '../models/bakong_link_account_verify_pin_result.dart';
import '../models/bill.dart';
import '../models/coin.dart';
import '../models/currency.dart';
import '../models/customer_service.dart';
import '../models/export_bills.dart';
import '../models/order.dart';
import '../models/paginations.dart';
import '../models/payee.dart';
import '../models/qrcode.dart';
import '../models/thunes/client.dart';
import '../models/user.dart';
import '../pages/country_picker.dart';
import '../providers/access_token.dart';
import 'date_range.dart';
import 'dio.dart';
import 'values.dart';
import '/modules/theme/models.dart';
import '/providers/me.dart';

part 'apis.g.dart';

@riverpod
Future<void> apiCheckVerificationCode(
  Ref ref, {
  required String countryCode,
  required String phoneNumber,
  required String verificationCode,
}) async {
  final dio = ref.watch(dioProvider);
  await dio.post(
    '/entrance/verifyCode',
    data: {
      'mobileArea': countryCode,
      'mobileNo': phoneNumber,
      'verifyCode': verificationCode,
    },
  );
}

@riverpod
Future<void> apiCheckPassword(Ref ref, {required String password}) async {
  final dio = ref.watch(dioProvider);
  await dio.post(
    '/user/center/checkOldLoginPassword',
    data: {'loginPassword': password},
  );
}

@riverpod
Future<String> apiSignup(Ref ref, SignupParams params) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post('/entrance/register', data: params.toJson());
  return response.apiData['token'];
}

@riverpod
Future<String> apiLogin(Ref ref, SigninParams params) async {
  final dio = ref.watch(dioProvider);
  final path = params.password != null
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
Future<Permissions> apiGetPermissions(Ref ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/user/appStyle/v2');
  return Permissions.fromJson(response.apiData);
}

@riverpod
Future<void> apiUpdateMyNickname(Ref ref, {required String nickname}) async {
  final dio = ref.watch(dioProvider);
  await dio.post('/user/center/change/userName', data: {'userName': nickname});
}

@riverpod
Future<void> apiUpdateMyAvatar(Ref ref, {required String avatarUrl}) async {
  final dio = ref.watch(dioProvider);
  await dio.post('/user/center/change/avatar', data: {'avatar': avatarUrl});
}

@riverpod
Future<void> apiUpdateMyPhoneNumber(
  Ref ref, {
  required String countryCode,
  required String phoneNumber,
}) async {
  final dio = ref.watch(dioProvider);
  await dio.post(
    '/user/center/change/mobile',
    data: {'mobileArea': countryCode, 'mobileNo': phoneNumber},
  );
}

@riverpod
Future<void> apiCheckPhoneNumber(
  Ref ref, {
  required String countryCode,
  required String phoneNumber,
}) async {
  final dio = ref.read(dioProvider);
  await dio.post(
    '/user/center/check/phone',
    data: {'mobileArea': countryCode, 'mobileNo': phoneNumber},
  );
}

@riverpod
Future<List<Coin>> apiGetCoinList(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/currency/list');
  final list = response.apiData as List;
  return list.map((e) => Coin.fromJson(e)).toList();
}

@riverpod
Future<List<BillAsset>> apiGetAssetList(Ref ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post('/currency/assetInfoList');
  final list = response.apiData as List;
  return list.map((e) => BillAsset.fromJson(e)).toList();
}

@riverpod
Future<AssetsInfo> apiGetAssetsInfo(Ref ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/user/account/asset');
  return AssetsInfo.fromJson(response.apiData);
}

@riverpod
Future<List<Advertisement>> apiGetAdvertisementList(
  Ref ref, {
  required int type,
}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/advertisement/list',
    data: {'pageIndex': 1, 'pageSize': 20, 'status': 1, 'type': type},
  );
  final list = response.apiData['rows'] as List;
  return list.map((e) => Advertisement.fromJson(e)).toList();
}

@riverpod
Future<Duration?> apiGetHomeAdvertisementInterval(Ref ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post('/advertisement/queryCarouselTime', data: {});
  final time = response.apiData['time'] as String?;
  if (time == null) return null;
  final decimal = Decimal.tryParse(time);
  if (decimal == null) return null;
  final milliseconds = (decimal * Decimal.parse('1000')).toDouble().toInt();
  return Duration(milliseconds: milliseconds);
}

@riverpod
Future<Pagination<Bill>> apiGetBillPagination(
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
      'currency': ?symbol,
    },
  );
  return Pagination<Bill>.fromJson(
    response.apiData,
    (json) => Bill.fromJson(json as Map<String, dynamic>),
  );
}

@riverpod
Future<List<CountryCode>> apiGetCountryList(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get('/pub/countryList');
  final list = response.apiData as List;
  return list.map<CountryCode>((e) => CountryCode.from(e)).toList();
}

@riverpod
Future<String> apiGetBalance(Ref ref, String coin) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/user/balance', data: {'symbol': coin});
  return response.apiData['balance'];
}

@riverpod
Future<String> apiGenerateReceiveQrcode(
  Ref ref, {
  required ReceiveQrcodeType receiveQrcode,
  String? amount,
  String? symbol,
  bool? forDownload,
}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/user/createQr',
    data: {
      'codeType': receiveQrcode.type,
      'download': ?forDownload,
      'amount': ?amount,
      'currency': ?symbol,
    },
  );
  return response.apiData;
}

@riverpod
Future<QrcodeInfo> apiGetReceiveQrcodeInfo(
  Ref ref, {
  required ReceiveQrcodeType receiveQrcode,
}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/user/qrCodeExtInfo',
    data: {'codeType': receiveQrcode.type},
  );
  return QrcodeInfo.fromJson(response.apiData);
}

/// 二维码识别
///
/// 如果识别为bakong码, 返回[Lanton2BakongPayee]实例
///
/// 如果识别为lanton内部账号, 返回[Lanton2LantonPayee]实例
@riverpod
Future<Payee> apiParseQrcode(Ref ref, {required String qrcode}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/user/get',
    data: {'code': qrcode, 'version': 1},
  );
  final qrcodeType = ReceiveQrcodeType.fromString(response.apiData['type']);
  if (qrcodeType == ReceiveQrcodeType.bakong) {
    return Lanton2BakongPayee.fromJson(response.apiData['dataObj']);
  } else {
    return Lanton2LantonPayee.fromJson(response.apiData['dataObj']);
  }
}

@riverpod
Future<BakongOrder> apiCreateBakongQrcodeOrder(
  Ref ref, {
  String? originalSymbol,
  String? originalAmount,
  required String symbol,
  required String amount,
  required String qrcode,
  String? remark,
}) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/mini/bakong/create',
    data: {
      'originCurrency': originalSymbol,
      'originAmount': originalAmount,
      'currency': symbol,
      'amount': amount,
      'qrCode': qrcode,
      'remark': ?remark,
    },
  );
  return BakongOrder.fromJson(response.apiData);
}

@riverpod
Future<void> apiPayBakongQrcodeOrder(
  Ref ref, {
  required String bakongNo,
  required String password,
  required String clientSign,
  String? remark,
}) async {
  final dio = ref.read(dioProvider);
  await dio.post(
    '/mini/bakong/pay',
    data: {
      'bakongNo': bakongNo,
      'payPassword': password,
      'clientSign': clientSign,
    },
  );
}

/// [payType] "0收款 1付款"
///
/// [transferType] TRANSFER_WALLET | TRANSFER_BANK
@riverpod
Future<Map> apiBakongQrcodeAmountLimit(
  Ref ref, {
  required String coin,
  required int payType,
  required String transferType,
}) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/mini/bakong/qr/amount/limit',
    data: {'currency': coin, 'payType': payType, 'transferType': transferType},
  );
  return response.data['data'];
}

/// 确认外部订单
@riverpod
Future<ExternalOrder> apiConfirmExternalOrder(
  Ref ref, {
  required String orderId,
}) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/merchant/collection/confirmOrder',
    data: {'bizNo': orderId},
  );
  return ExternalOrder.fromJson(response.apiData);
}

/// 查询外部订单详情
@riverpod
Future<ExternalOrderDetail> apiGetExternalOrderDetail(
  Ref ref,
  String bizNo,
  String bizType,
) async {
  final dio = ref.watch(dioProvider);
  final data = {'bizNo': bizNo, 'bizType': bizType};
  final response = await dio.post('/order/detail', data: data);
  return ExternalOrderDetail.fromJson(response.apiData);
}

/// 支付外部订单
@riverpod
Future<void> apiPayExternalOrder(
  Ref ref, {
  required String orderId,
  required String symbol,
  required String amount,
  required String bizType,
  required String password,
  required String clientSign,
}) async {
  final dio = ref.read(dioProvider);
  await dio.post(
    '/pay',
    data: {
      'orderNo': orderId,
      'currency': symbol,
      'amount': amount,
      'bizType': bizType,
      'payWay': 'BALANCE',
      'pwd': password,
      'clientSign': clientSign,
    },
  );
}

@riverpod
Future<void> apiCancelExternalOrder(Ref ref, String bizNo) async {
  final dio = ref.read(dioProvider);
  await dio.post('/merchant/collection/closeOrder', data: {'bizNo': bizNo});
}

@riverpod
Future<void> apiPayMobileRechargeOrder(
  Ref ref, {
  required String orderId,
  required String password,
  required String clientSign,
}) async {
  final dio = ref.read(dioProvider);
  await dio.post(
    '/recharge/pay',
    data: {
      'orderNo': orderId,
      'payPassword': password,
      'clientSign': clientSign,
    },
  );
}

@riverpod
Future<User> apiGetUserInfo(Ref ref, {required String userId}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post('/user/detail', data: {'bizNo': userId});
  return User.fromJson(response.apiData);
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

@riverpod
Future<void> apiUpdateLanguage(
  Ref ref, {
  required String languageRegionCode,
}) async {
  final dio = ref.watch(dioProvider);
  await dio.post(
    '/user/center/updateLange',
    data: {'lang': languageRegionCode},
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
  final path = (token != null)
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

/// 查询用户是否设置密码和PIN码
@riverpod
Future<UserSecurity> apiCheckUserSecurity(
  Ref ref, {
  required String telCode,
  required String telNo,
}) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/entrance/check/set/exist/password',
    data: {'mobileArea': telCode, 'mobileNo': telNo},
  );
  return UserSecurity.from(response.apiData);
}

/// 通过token查询用户是否设置密码和PIN码
@riverpod
Future<UserSecurity> apiCheckUserSecurityWithToken(
  Ref ref,
  String token,
) async {
  final uniqueDio = ref.read(dioProvider);
  final dio = Dio()
    ..options = uniqueDio.options
    ..options.headers['app-token'] = token;
  final response = await dio.get('/user/center/queryUserSetPassword');
  return UserSecurity.from(response.apiData);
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
  final dio = Dio()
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
  final dio = Dio()
    ..options = uniqueDio.options
    ..options.headers['app-token'] = token;
  await dio.post('/user/center/setPayPassword', data: {'payPassword': code});
}

@riverpod
Future<void> apiUpdatePinCode(
  Ref ref, {
  required String pinCode,
  required String oldPinCode,
  required String verificationCode,
}) async {
  final dio = ref.watch(dioProvider);
  await dio.post(
    '/user/center/updatePinCode',
    data: {
      'payPassword': pinCode,
      'oldPassword': oldPinCode,
      'code': verificationCode,
    },
  );
}

@riverpod
Future<List<Currency>> apiGetCurrencies(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/currency/list');
  return response.apiData.map<Currency>((e) => Currency.fromJson(e)).toList();
}

/// 上传文件
@riverpod
Future<String> apiUploadFile(
  Ref ref, {
  required File file,
  Function(int, int)? onProgress,
}) async {
  final dio = ref
      .watch(dioProvider)
      .cloned(connectTimeout: const Duration(seconds: 42));
  final fileName = file.path.substring(file.path.lastIndexOf('/') + 1);
  final formData = FormData.fromMap({
    'file': [await MultipartFile.fromFile(file.path, filename: fileName)],
  });
  final response = await dio.post(
    '/amazonS3/upload',
    data: formData,
    onSendProgress: onProgress,
  );
  return response.apiData['url'];
}

/// 获取客服联系电话
@riverpod
Future<String> apiGetCustomerServiceTelNo(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get('/user/center/getCustomer/mobile');
  return response.data['data'];
}

@riverpod
Future<String> apiAuthorizeApp(
  Ref ref, {
  required String authAppId,
  required String authState,
  required String authSign,
}) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/user/auth/create',
    data: {'appId': authAppId, 'state': authState, 'sign': authSign},
  );
  return response.apiData['code'];
}

/// Thunes related API
@riverpod
Future<List<ThunesCurrencyConfig>> apiThunesGetCurrencyConfigList(
  Ref ref,
) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get(
    '/withdrawThunesSubmit/queryEnableWithdrawConfig',
  );
  final list = response.apiData as List;
  return list.map((e) => ThunesCurrencyConfig.fromJson(e)).toList();
}

@riverpod
Future<List<ThunesCountry>> apiThunesGetCountryList(Ref ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/withdrawThunesSubmit/queryCountry');
  final list = response.apiData as List;
  return list.map((e) => ThunesCountry.fromJson(e)).toList();
}

@riverpod
Future<bool> apiThunesCheckCreditCardNumber(
  Ref ref, {
  required String creditCardNumber,
}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/withdrawThunesSubmit/checkBankCardNumberSupport',
    data: {'bankCardNumber': creditCardNumber},
  );
  return response.apiData;
}

@riverpod
Future<void> apiThunesUpdateTemplate(
  Ref ref, {
  String? id,
  required Map creditInfo,
  required Map beneficiaryInfo,
  required Map senderInfo,
  required String withdrawCurrencyCode,
  required String withdrawCountryCode,
  required String withdrawCountryName,
  required String withdrawWayId,
  required String withdrawWayName,
}) async {
  final dio = ref.watch(dioProvider);
  await dio.post(
    '/withdrawThunesTemplate/editPartnerInfo',
    data: {
      'templateCode': id,
      'creditInfo': convert.jsonEncode(creditInfo),
      'receiverInfo': convert.jsonEncode(beneficiaryInfo),
      'payerInfo': senderInfo,
      'withdrawCountryCode': withdrawCountryCode,
      'withdrawCountryName': withdrawCountryName,
      'withdrawCurrencyCode': withdrawCurrencyCode,
      'withdrawWayId': withdrawWayId,
      'withdrawWayName': withdrawWayName,
    },
  );
}

@riverpod
Future<void> apiThunesDeletePayee(Ref ref, {required String id}) async {
  final dio = ref.watch(dioProvider);
  await dio.post('/withdrawThunesTemplate/delTemplate/$id');
}

@riverpod
Future<Pagination<ThunesContact>> apiThunesGetContactPagination(
  Ref ref, {
  required int pageNumber,
  required int pageSize,
  String? withdrawWayId,
}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/withdrawThunesTemplate/queryTemplate',
    data: {
      'pageIndex': pageNumber,
      'pageSize': pageSize,
      'withdrawWayId': withdrawWayId,
    },
  );
  return Pagination<ThunesContact>.fromJson(
    response.apiData,
    (json) => ThunesContact.fromJson(json as Map<String, dynamic>),
  );
}

@riverpod
Future<ThunesSavedSender?> apiThunesGetSavedSender(
  Ref ref, {
  required String withdrawWayId,
}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/withdrawThunesPayerInfo/queryPayerInfo',
    data: {'withdrawWayId': withdrawWayId},
  );
  if (response.apiData == null) return null;
  return ThunesSavedSender.fromJson(response.apiData);
}

@riverpod
Future<ThunesRate> apiThunesGetRate(
  Ref ref, {
  required String currencyCode,
  required String detailConfigCode,
  required String withdrawWayId,
}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/withdrawThunesSubmit/queryCreateOrderBaseInfo',
    data: {
      'currencyCode': currencyCode,
      'detailConfigCode': detailConfigCode,
      'withdrawWayId': withdrawWayId,
    },
  );
  return ThunesRate.fromJson(response.apiData);
}

@riverpod
Future<ThunesFee> apiThunesGetFee(
  Ref ref, {
  required String calculateRate,
  required String detailConfigCode,
  required String withdrawAmount,
}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/withdrawThunesSubmit/computeAmountDetailUsd',
    data: {
      'calculateRate': calculateRate,
      'detailConfigCode': detailConfigCode,
      'withdrawAmount': withdrawAmount,
    },
  );
  return ThunesFee.fromJson(response.apiData);
}

@riverpod
Future<ThunesResponsedOrder> apiThunesCreateOrder(
  Ref ref, {
  required Map creditInfo,
  required Map senderInfo,
  required Map beneficiaryInfo,
  required String calculateRate,
  required String detailConfigCode,
  required String payAmount,
  required String feeAmount,
  required String withdrawAmount,
  required String withdrawCountryCode,
  required String withdrawCountryName,
  required String withdrawCurrencyCode,
  required String withdrawWayId,
  required String withdrawWayName,
}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/withdrawThunesSubmit/createOrder',
    data: {
      'creditInfo': convert.jsonEncode(creditInfo),
      'payerInfo': convert.jsonEncode(senderInfo),
      'receiverInfo': convert.jsonEncode(beneficiaryInfo),
      'calculateRate': calculateRate,
      'detailConfigCode': detailConfigCode,
      'payAmount': payAmount,
      'feeAmount': feeAmount,
      'withdrawAmount': withdrawAmount,
      'withdrawCountryCode': withdrawCountryCode,
      'withdrawCountryName': withdrawCountryName,
      'withdrawCurrencyCode': withdrawCurrencyCode,
      'withdrawWayId': withdrawWayId,
      'withdrawWayName': withdrawWayName,
    },
  );
  return ThunesResponsedOrder.fromJson(response.apiData);
}

@riverpod
Future<void> apiThunesPayOrder(
  Ref ref, {
  required String orderId,
  required String password,
  required String clientSign,
  String? remark,
}) async {
  final dio = ref.read(dioProvider);
  await dio.post(
    '/withdrawThunesSubmit/payOrder',
    data: {'withdrawCode': orderId, 'pwd': password, 'clientSign': clientSign},
  );
}

@riverpod
Future<ThunesOrder> apiThunesGetOrder(
  Ref ref, {
  required String orderId,
}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/withdrawThunesRecord/detail/$orderId');
  return ThunesOrder.fromJson(response.apiData);
}

@riverpod
Future<Pagination<ThunesOrder>> apiThunesGetOrderPagination(
  Ref ref, {
  required int pageNumber,
  required int pageSize,
}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/withdrawThunesRecord/queryRecord',
    data: {'pageIndex': pageNumber, 'pageSize': pageSize},
  );
  return Pagination<ThunesOrder>.fromJson(
    response.apiData,
    (json) => ThunesOrder.fromJson(json as Map<String, dynamic>),
  );
}

/// 查询用户转账额度
///
/// [bizType] TRANSFER_WALLET | TRANSFER | TRANSFER_BANK
@riverpod
Future<String> apiGetAmountRemains(
  Ref ref, {
  required String bizType,
  required String coin,
}) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/mini/transfer/getRemainDailyAmount',
    data: {'bizType': bizType, 'currency': coin},
  );
  return response.apiData['remainAmount'];
}

/// Web 授权登录
@riverpod
Future<void> apiWebLogin(Ref ref, String code) async {
  final dio = ref.read(dioProvider);
  await dio.post('/batchTransfer/authLogin', data: {'loginCode': code});
}

// App Update
@riverpod
Future<AppUpdate?> apiGetAppUpdate(Ref ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/appversion/query',
    data: {
      'client': Platform.isIOS ? 'IOS' : 'ANDROID',
      'pageIndex': 1,
      'pageSize': 10,
    },
  );
  final list = response.apiData['rows'] as List;
  if (list.isEmpty) {
    return null;
  }
  return AppUpdate.fromJson(list[0]);
}

enum H5UrlType { WOWNOW, EZSPA, NEOLINKS }

/// 获取h5链接
///
/// type: [H5UrlType] 链接类型
@riverpod
Future<String> apiGetH5Url(Ref ref, H5UrlType type) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/user/auth/getH5Url',
    data: {'type': type.name},
  );
  return response.apiData;
}

@riverpod
/// 导出账单
Future<void> apiAddExportBillsRecord(
  Ref ref, {
  String? currency, // 币种编码
  required String email, // 邮箱
  required String exportType, // 导出类型 PDF or EXCEL
}) {
  final dio = ref.watch(dioProvider);
  final dateProvider = dateRangeProvider(DateRangeClan.exportBills);
  final dateRange = ref.read(dateProvider);
  final startDate = dateRange.start;
  final endDate = dateRange.end;

  return dio
      .post(
        '/mini/bill/addExportRecord',
        data: {
          'currency': ?currency,
          'email': email,
          'exportType': exportType,
          if (startDate != null) 'monthStart': startDate.yyyyMMddHHmmss,
          if (endDate != null) 'monthEnd': endDate.yyyyMMddHHmmss,
        },
      )
      .then((response) => response.apiData);
}

/// 导出账单历史记录
@riverpod
class ApiExportBillsList extends _$ApiExportBillsList {
  bool _isLoading = false;

  @override
  Future<Pagination<ExportBillsInfo>> build({int pageIndex = 1}) =>
      _build(pageIndex: pageIndex);

  Future<Pagination<ExportBillsInfo>> _build({required int pageIndex}) {
    _isLoading = true;

    final dio = ref.watch(dioProvider);

    return dio
        .post(
          '/mini/bill/exportHistory',
          data: {'pageIndex': pageIndex, 'pageSize': 15},
        )
        .then(
          (response) => Pagination<ExportBillsInfo>.fromJson(
            response.apiData,
            (json) => ExportBillsInfo.fromJson(json as Map<String, dynamic>),
          ),
        )
        .whenComplete(() {
          _isLoading = false;
        });
  }

  Future<void> loadMore({
    String? categoryCode,
    DateTime? startTime,
    DateTime? endTime,
  }) {
    if (_isLoading || state.isLoading || state.value.isNull) {
      return Future.value();
    }

    final Pagination<ExportBillsInfo>(:pageNumber, :items, :totalPages) =
        state.requireValue;
    if (pageNumber >= totalPages) {
      return Future.value();
    }

    return _build(pageIndex: pageNumber + 1).then((result) {
      state = AsyncValue.data(
        state.requireValue.copyWith(
          pageNumber: result.pageNumber,
          totalPages: result.totalPages,
          pageSize: result.pageSize,
          totalItems: result.totalItems,
          items: [...items, ...result.items],
        ),
      );
    });
  }
}

@riverpod
/// bakong 关联账户信息
Future<BakongLinkAccountInfo> apiBakongLinkAccountInfo(Ref ref) {
  final dio = ref.watch(dioProvider);

  return dio
      .get('/user/bakong/link-account/info')
      .then((response) => BakongLinkAccountInfo.fromJson(response.apiData));
}

@riverpod
/// 添加 bakong pin
Future<void> apiBakongLinkAccountAddPin(Ref ref, {
  required String pin,
}) {
  final dio = ref.watch(dioProvider);

  return dio
    .post(
      '/user/bakong/link-account/addPin',
      data: {
        'pin': pin,
      }
    )
    .then((response) => response.apiData);
}

@riverpod
/// 修改pin-校验旧pin
Future<BakongLinkAccountVerifyPinResult> apiBakongLinkAccountVerifyPin(Ref ref, {
  required String pin,
}) {
  final dio = ref.watch(dioProvider);

  return dio
    .post(
      '/user/bakong/link-account/verifyPin',
      data: {
        'pin': pin,
      }
    )
    .then((response) => BakongLinkAccountVerifyPinResult.fromJson(response.apiData));
}

@riverpod
/// 修改pin-发送验证码
Future<void> apiBakongLinkAccountModifyPinSendCode(Ref ref, {
  required String sn,
}) {
  final dio = ref.watch(dioProvider);
  final result = ref.read(objectValueProvider<BakongLinkAccountVerifyPinResult>(.bakongLinkAccountVerifyPinResult));

  return dio
    .post(
      '/user/bakong/link-account/modifyPinSendCode',
      data: {
        'sn': result?.sn,
      }
    )
    .then((response) => response.apiData);
}

@riverpod
/// 修改pin-校验验证码
Future<bool> apiBakongLinkAccountModifyPinVerifiyCode(Ref ref, {
  required String code,
}) {
  final dio = ref.watch(dioProvider);
  final result = ref.read(objectValueProvider<BakongLinkAccountVerifyPinResult>(.bakongLinkAccountVerifyPinResult));

  return dio
    .post(
      '/user/bakong/link-account/pinVerifiyCode',
      data: {
        'sn': result?.sn,
        'code': code,
      }
    )
    .then((response) => true);
}

@riverpod
/// 修改pin-输入新pin码
Future<void> apiBakongLinkAccountModifyPin(Ref ref, {
  required String pin,
}) {
  final dio = ref.watch(dioProvider);
  final result = ref.read(objectValueProvider<BakongLinkAccountVerifyPinResult>(.bakongLinkAccountVerifyPinResult));

  return dio
    .post(
      '/user/bakong/link-account/modifyPin',
      data: {
        'sn': result?.sn,
        'pin': pin,
      }
    )
    .then((response) => response.apiData);
}

@riverpod
/// 查看pin
Future<String> apiBakongLinkAccountShowPin(Ref ref, {
  String? payPassword,
}) {
  final dio = ref.watch(dioProvider);

  return dio.post('/user/bakong/link-account/showPin', data: {
    'payPassword': ?payPassword
  }).then((response) => response.apiData);
}

@riverpod
/// 撤销pin
Future<void> apiBakongLinkAccountRevokePin(Ref ref) {
  final dio = ref.watch(dioProvider);

  return dio.post('/user/bakong/link-account/revokePin');
}

/// 获取客服类型列表
@riverpod
Future<List<CustomerServiceType>> apiGetCustomerServiceTypes(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get('/user/center/getCustomerTypeList');
  return (response.apiData as List)
      .map<CustomerServiceType>((e) => CustomerServiceType.fromJson(e))
      .toList();
}

/// 根据客服类型获取客服列表
@riverpod
Future<List<CustomerService>> apiGetCustomerServices(Ref ref, CustomerServiceType type) async {
  final dio = ref.read(dioProvider);
  final data = {
    'bizType': type.value,
    'desc': type.label,
  };
  final response = await dio.post('/user/center/getCustomer/list', data: data);
  return (response.apiData as List)
      .map<CustomerService>((e) => CustomerService.from(e))
      .toList();
}

/// 查询可用皮肤
@riverpod
Future<List<AppThemeItem>> apiGetAvailableThemes(Ref ref) async {
  final dio = ref.read(dioProvider);
  final vipLevel = ref.read(meProvider).value?.vipLevel;
  final data = {
    'scope': '0,$vipLevel',
    'enabled': true,
  };
  final response = await dio.post('/theme/queryAvailableForList', data: data);
  return (response.apiData as List)
      .map<AppThemeItem>((e) => AppThemeItem.fromJson(e))
      .toList();
}

extension on Response {
  dynamic get apiData => data['data'];
}
