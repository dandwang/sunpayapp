import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../i18n/strings.g.dart';
import '../models/apis.dart';
import '../providers/locale.dart';
import '../utils/logger.dart';
import '../utils/routes.dart';
import 'access_token.dart';
import 'router.dart';

part 'dio.g.dart';

// const _baseURL = '$server/app/wallet-app';

final baseURL = switch (const String.fromEnvironment('ENV')) {
  'lanton' => 'https://dev-sunpay-api.paiops.com/app/wallet-app/',
  'prod' => '',
  'uat' => '',
  'dev' => 'https://dev-sunpay-api.paiops.com/app/wallet-app/',
  _ => 'https://dev-sunpay-api.paiops.com/app/wallet-app/',
};

@riverpod
Dio dio(Ref ref) {
  logRef(ref, 'DioProvider');
  final dio = Dio();
  ref.listen(accessTokenProvider, (_, accessToken) {
    logger.d('DioProvider accessToken -> $accessToken');
    dio.setAccessToken(accessToken);
  }, fireImmediately: true);
  ref.listen(localeProvider, (_, locale) {
    dio.setLanguage(locale.valueOrNull);
  }, fireImmediately: true);
  dio.options.baseUrl = baseURL;
  dio.options.contentType = Headers.jsonContentType;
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

@riverpod
Dio unauthedDio(Ref ref) {
  logRef(ref, 'UnauthedDioProvider');
  final dio = Dio();
  dio.options.baseUrl = baseURL;
  dio.options.contentType = Headers.jsonContentType;
  dio.interceptors.add(
    QueuedInterceptorsWrapper(
      onResponse: (response, handler) {
        if (kDebugMode) _printResponse(response);
        // ignore response type, check if it is successful only
        // final apiResponse = APIResponse<()>.fromJson(response.data, (_) => ());
        // if (apiResponse.success) {
        //   handler.next(response);
        // } else {
        //   handler.reject(
        //     DioException(
        //       requestOptions: response.requestOptions,
        //       message: apiResponse.msg,
        //     ),
        //   );
        // }
        handler.next(response);
      },
      onError: (error, handler) {
        if (kDebugMode) _printError(error);
        handler.next(error);
      },
    ),
  );
  return dio;
}

extension on Dio {
  static const accessTokenKey = 'app-token';

  // String? get accessToken {
  //   return options.headers[accessTokenKey];
  // }

  void setAccessToken(String? accessToken) {
    if (accessToken != null) {
      options.headers[accessTokenKey] = accessToken;
    } else {
      options.headers.remove(accessTokenKey);
    }
  }

  void setLanguage(AppLocale? language) {
    if (language != null) {
      options.headers['lang'] = language.languageRegionCode;
    }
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
