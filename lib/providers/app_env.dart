import 'dart:async';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

import '../i18n/strings.g.dart';
import '../utils/constants.dart';
import '../utils/overlays.dart';
import 'shared_preferences.dart';

part 'app_env.g.dart';

const _validEnvs = ['dev', 'uat', 'prod'];

@riverpod
class CurrentEnv extends _$CurrentEnv {
  @override
  String build() {
    final prefs = ref.read(sharedPrefsProvider);
    final saved = prefs.currentEnv;
    if (saved != null && _validEnvs.contains(saved)) return saved;
    return buildEnv;
  }

  void set(String value) {
    state = value;
    unawaited(ref.read(sharedPrefsProvider).setCurrentEnv(value));
  }
}

@riverpod
class TalkerEnabled extends _$TalkerEnabled {
  @override
  bool build() {
    return ref.read(sharedPrefsProvider).talkerEnabled;
  }

  void set(bool value) {
    state = value;
    unawaited(ref.read(sharedPrefsProvider).setTalkerEnabled(value));
  }
}

/// 主请求 base URL
@riverpod
Future<String> apiBaseUrl(Ref ref) async {
  final host = await ref.watch(hostProvider.future);
  return '$host/app/wallet-app';
}

/// 文档 H5 base URL
@riverpod
String? h5DocBaseURL(Ref ref) {
  final host = ref.watch(hostProvider).value;
  if (host == null) return null;
  return replaceSubdomain(host, 'lantonpay-h5-docs');
}

@riverpod
Future<String> host(Ref ref) async {
  final env = ref.watch(currentEnvProvider);
  if (env == AppEnv.prod) {
    final builtInHost = await ref.watch(
      availableHostProvider(builtInHosts).future,
    );
    if (builtInHost != null) {
      return builtInHost;
    }
    final remoteHosts = await ref.watch(remoteHostsProvider.future);
    final remoteHost = await ref.watch(
      availableHostProvider(remoteHosts).future,
    );
    if (remoteHost != null) {
      return remoteHost;
    }
    showToast(t.error.common.network);
    throw Exception('No available host found');
  }
  return apiHostForEnv(env);
}

@riverpod
Future<String?> availableHost(Ref ref, List<String> urls) async {
  for (final url in urls) {
    try {
      final response = await Dio()
          .get('$url/app/health')
          .timeout(const Duration(seconds: 5));
      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        ref
            .read(sharedPrefsProvider)
            .setLastConnectedApiBaseUrl('$url/app/wallet-app');
        return url;
      }
    } catch (e) {
      continue;
    }
  }
  return null;
}

@riverpod
Future<List<String>> remoteHosts(Ref ref) async {
  final response = await Dio().get(
    'https://d3csgsgs36dcpw.cloudfront.net/peppa',
  );
  final data = response.data;
  final key = encrypt.Key.fromUtf8(aesKey);
  final iv = encrypt.IV.fromUtf8(aesIV);
  final encrypter = encrypt.Encrypter(encrypt.AES(key));
  final decrypted = encrypter.decrypt(
    encrypt.Encrypted.from64(data.trim()),
    iv: iv,
  );
  return decrypted.split(',');
}

String replaceSubdomain(String url, String replacement) {
  final uri = Uri.parse(url);
  final host = uri.host;
  final firstDot = host.indexOf('.');
  if (firstDot <= 0) return url; // 没有点或主机异常就原样返回

  final newHost =
      '$replacement${host.substring(firstDot)}'; // replacement + .qenke.com
  return uri.replace(host: newHost).toString();
}

String generateEncryptedUrls(List<String> urls) {
  // final plainText = 'https://api.qenke.com,https://paipay-api.usentus.com';
  // output: 3oA5Vhfd2l1Gmnfy206Nyu8Z/nMJWpJFozrJbBl5ckh2o9uSsiwISLcqGVDt6HE0s/4pUrAxrz0ReWZqv7g8RQ==
  final plainText = urls.join(',');
  final key = encrypt.Key.fromUtf8(aesKey);
  final iv = encrypt.IV.fromUtf8(aesIV);
  final encrypter = encrypt.Encrypter(encrypt.AES(key));
  final encrypted = encrypter.encrypt(plainText, iv: iv);
  return encrypted.base64;
}

