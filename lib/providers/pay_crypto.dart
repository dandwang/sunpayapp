import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../providers/dio.dart';
import '../utils/pay_crypto.dart';

part 'pay_crypto.g.dart';

@Riverpod(keepAlive: true)
class PayCryptoInstance extends _$PayCryptoInstance {
  @override
  PayCrypto build() {
    return PayCrypto();
  }

  /// 签名
  /// 
  /// 判断密钥是否过期
  /// 
  /// case true: 重新交换密钥并返回签名内容
  /// 
  /// case false: 直接签名并返回签名内容
  Future<String> sign(String content) async {
    bool pass = await ref.watch(verifySecretProvider(state.publicKeyText).future);
    if (!pass) {
      state.reset();
      final response = await ref.watch(publicKeyExchangeProvider(state.publicKeyText).future);
      final remotePublicKey = response['pubKeyStr'];
      state.encrypt(remotePublicKey);
      await ref.watch(pushPublicKeyProvider(state.safePublicKeyText).future);
    }
    return state.sign(content);
  }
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