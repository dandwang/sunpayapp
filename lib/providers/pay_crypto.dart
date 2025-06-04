import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/providers/dio.dart';
import 'package:sunpay/utils/pay_crypto.dart';

part 'pay_crypto.g.dart';

/// 安全三步走
///
/// step1: [publicKeyExchange]
///
/// step2: [pushPublicKey]
///
/// step3: [verifySecret]
@riverpod
Future<bool> guardSafe(Ref ref, PayCrypto crypto) async {
  final resp1 = await ref.watch(publicKeyExchangeProvider(crypto.publicKeyText).future);
  final remotePublicKey = resp1['pubKeyStr'];
  crypto.encrypt(remotePublicKey);
  await ref.watch(pushPublicKeyProvider(crypto.safePublicKeyText).future);
  return await ref.watch(verifySecretProvider(crypto.publicKeyText).future);
}

/// 密钥交换
///
/// 成功返回 { "pubKeyStr": 'xxx', "success": true/false }
@riverpod
Future<Map> publicKeyExchange(Ref ref, String publicKey) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post('/user/risk/secretExchange', data: { 'publicKey': publicKey });
  return response.data['data'];
}

/// 推送新的密钥
///
/// 成功返回 { "expireTime": 'xxx', "success": true/false }
@riverpod
Future<Map> pushPublicKey(Ref ref, String publicKey) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post('/user/risk/pushPubKeyStr', data: { 'publicKey': publicKey });
  return response.data['data'];
}

/// 密钥验证
@riverpod
Future<bool> verifySecret(Ref ref, String publicKey) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post('/user/risk/verify', data: { 'publicKey': publicKey });
  return response.data['data'];
}

/// 校验密码
// @riverpod
// Future<bool> checkPassword(Ref ref, String pwd) async {
//   final me = await ref.watch(meProvider.future);
//   final dio = ref.watch(dioProvider);
//   final response = await dio.post('/user/checkPayPassword', data: { 'userNo': me?.id, 'value': pwd });
//   return response.data['data'];
// }