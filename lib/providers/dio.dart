import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:lanton/providers/utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../i18n/strings.g.dart';
import '../models/apis.dart';
import '../providers/locale.dart';
import '../utils/logger.dart';
import 'access_token.dart';

part 'dio.g.dart';

final _apiBaseURL = switch (const String.fromEnvironment('ENV')) {
  'prod' => 'https://lantonpay-api.usentus.com/app/wallet-app',
  'uat' => 'https://lantonpay-api.nppuat.com/app/wallet-app',
  _ => 'https://dev-lantonpay-api.paiops.com/app/wallet-app',
};

const _accessTokenKey = 'app-token';

@riverpod
Dio dio(Ref ref) {
  logRef(ref, 'DioProvider');
  final dio = Dio();
  ref.listen(accessTokenProvider, (_, accessToken) {
    logger.d('DioProvider listen accessToken -> $accessToken');
    dio.setAccessToken(accessToken);
  }, fireImmediately: true);
  ref.listen(localeProvider, (_, asyncLocale) {
    logger.d('DioProvider listen locale -> $asyncLocale');
    if (asyncLocale.value case final locale?) {
      dio.setLanguage(locale.languageRegionCode);
    }
  }, fireImmediately: true);
  dio.options.baseUrl = _apiBaseURL;
  dio.options.contentType = Headers.jsonContentType;
  dio.setLanguage(LocaleSettings.currentLocale.languageRegionCode);
  dio.options.headers['equipmentId'] = '1';

  dio.interceptors.add(
    QueuedInterceptorsWrapper(
      onResponse: (response, handler) {
        if (kDebugMode) _printResponse(response);
        // ignore response type, check if it is successful only
        final apiResponse = APIResponse<()>.fromJson(response.data, (_) => ());
        if (apiResponse.success) {
          handler.resolve(response);
        } else {
          handler.reject(
            DioException(
              requestOptions: response.requestOptions,
              message: apiResponse.msg,
            ),
          );
        }
      },
      onError: (error, handler) {
        if (kDebugMode) _printError(error);
        if (error.response?.statusCode == 401) {
          // access token is missing or expired, force user to logout
          final reason = error.requestOptions.headers[_accessTokenKey] != null
              ? t.user.tokenExpired
              : null;
          handler.reject(DioException(requestOptions: error.requestOptions));
          ref.read(utilsProvider.notifier).logout(reason: reason);
        } else {
          /// Always showing network error
          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              message: t.error.common.network,
            ),
          );
        }
      },
    ),
  );
  return dio;
}

extension on Dio {
  void setAccessToken(String? accessToken) {
    if (accessToken != null) {
      options.headers[_accessTokenKey] = accessToken;
    } else {
      options.headers.remove(_accessTokenKey);
    }
  }

  void setLanguage(String languageRegionCode) {
    options.headers['lang'] = languageRegionCode;
  }
}

const _charLength = 20;

void _printResponse(Response r) {
  logger.d('${"*" * _charLength} API Request ${"*" * _charLength}');
  logger.i('${r.requestOptions.method}: ${r.realUri}');
  logger.d('Headers: ${r.requestOptions.headers}');
  logger.d('Body: ${r.requestOptions.data}');
  logger.d('Response: ${r.data}');
}

void _printError(DioException e) {
  logger.d('${"*" * _charLength} API Request Error ${"*" * _charLength}');
  logger.i('${e.requestOptions.method}: ${e.requestOptions.uri}');
  logger.d('Headers: ${e.requestOptions.headers}');
  logger.d('Body: ${e.requestOptions.data}');
  logger.e('Error: ${e.response?.statusCode} ${e.message}');
}
