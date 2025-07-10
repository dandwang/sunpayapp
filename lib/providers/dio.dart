import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/utils/overlays.dart';

import '../i18n/strings.g.dart';
import '../models/apis.dart';
import '../providers/locale.dart';
import '../utils/logger.dart';
import '../utils/routes.dart';
import 'access_token.dart';
import 'router.dart';

part 'dio.g.dart';

final _apiBaseURL = switch (const String.fromEnvironment('ENV')) {
  'lantonprod' => '',
  'lantonuat' => 'https://sunpay-api.nppuat.com/app/wallet-app/',
  'lantondev' => 'https://dev-sunpay-api.paiops.com/app/wallet-app/',
  'prod' => '',
  'uat' => 'https://sunpay-api.nppuat.com/app/wallet-app/',
  _ => 'https://dev-sunpay-api.paiops.com/app/wallet-app/',
};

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
    if (asyncLocale.valueOrNull case final locale?) {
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
          handler.next(response);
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
          // access token expired, force user to login again
          ref
              .read(routerProvider)
              .goNamed(
                AppRoute.login.name,
                queryParameters: {
                  AppRouteQueryParameter.reason.name: t.user.tokenExpired,
                },
              );
          ref.read(accessTokenProvider.notifier).set(null);
          hideLoading();
          dio.close(force: true);
        } else {
          /// Always showing network error
          handler.next(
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
    const accessTokenKey = 'app-token';
    if (accessToken != null) {
      options.headers[accessTokenKey] = accessToken;
    } else {
      options.headers.remove(accessTokenKey);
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
  logger.d('${"*" * _charLength} API Request ${"*" * _charLength}');
  logger.i('${e.requestOptions.method}: ${e.requestOptions.uri}');
  logger.d('Headers: ${e.requestOptions.headers}');
  logger.d('Body: ${e.requestOptions.data}');
  logger.e('Error: ${e.response?.statusCode} ${e.message}');
}
