import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

import '../common/extensions/async_value.dart';
import '../i18n/strings.g.dart';
import '../models/apis.dart';
import '../providers/locale.dart';
import '../utils/logger.dart';
import 'access_token.dart';
import 'app_env.dart';
import 'shared_preferences.dart';
import 'talker.dart';
import 'utils.dart';

part 'dio.g.dart';

const _accessTokenKey = 'app-token';

@riverpod
Dio dio(Ref ref) {
  logRef(ref, 'DioProvider');
  final dio = Dio();
  final lastConnectedApiBaseUrl = ref
      .read(sharedPrefsProvider)
      .lastConnectedApiBaseUrl;
  logger.d(
    '💡💡💡 DioProvider lastConnectedApiBaseUrl $lastConnectedApiBaseUrl',
  );
  if (lastConnectedApiBaseUrl != null) {
    dio.options.baseUrl = lastConnectedApiBaseUrl;
  }
  ref.listen(apiBaseUrlProvider, (_, asyncValue) {
    logger.d(
      '💡💡💡 DioProvider lastConnectedApiBaseUrl1 $asyncValue',
    );
    if (!asyncValue.ready) return;
    logger.d(
      '💡💡💡 DioProvider lastConnectedApiBaseUrl2 $asyncValue',
    );
    dio.options.baseUrl = asyncValue.requireValue;
  }, fireImmediately: true);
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
  dio.options.contentType = Headers.jsonContentType;
  dio.setLanguage(LocaleSettings.currentLocale.languageRegionCode);
  dio.setUtcOffset(DateTime.now().timeZoneOffset.inHours);
  dio.options.headers['equipmentId'] = '1';

  dio.interceptors.add(
    TalkerDioLogger(
      talker: talker,
      settings: const TalkerDioLoggerSettings(
        printRequestHeaders: true,
        printResponseHeaders: false,
        printResponseMessage: true,
      ),
    ),
  );
  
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
              response: response,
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
        }
        else if (kDebugMode) {
          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              message: error.message,
              type: error.type,
            ),
          );
        }
        else if (error.response?.statusCode == 429) { // 操作频繁
          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              message: t.error.common.operations,
              type: error.type,
            ),
          );
        }
        else {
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

extension DioExtension on Dio {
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

  void setUtcOffset(int offset) {
    options.headers['offsetHours'] = offset;
  }

  Dio cloned({
    String? method,
    String? baseUrl,
    Map<String, dynamic>? queryParameters,
    String? path,
    Duration? connectTimeout,
    Duration? receiveTimeout,
    Duration? sendTimeout,
    Map<String, Object?>? extra,
    Map<String, Object?>? headers,
    bool? preserveHeaderCase,
    ResponseType? responseType,
    String? contentType,
    bool Function(int?)? validateStatus,
    bool? receiveDataWhenStatusError,
    bool? followRedirects,
    int? maxRedirects,
    bool? persistentConnection,
    FutureOr<List<int>> Function(String, RequestOptions)? requestEncoder,
    FutureOr<String?> Function(List<int>, RequestOptions, ResponseBody)?
    responseDecoder,
    ListFormat? listFormat,
  }) => clone(
    options: options.copyWith(
      method: method,
      baseUrl: baseUrl,
      queryParameters: queryParameters,
      path: path,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      sendTimeout: sendTimeout,
      extra: extra,
      headers: headers,
      preserveHeaderCase: preserveHeaderCase,
      responseType: responseType,
      contentType: contentType,
      validateStatus: validateStatus,
      receiveDataWhenStatusError: receiveDataWhenStatusError,
      followRedirects: followRedirects,
      maxRedirects: maxRedirects,
      persistentConnection: persistentConnection,
      requestEncoder: requestEncoder,
      responseDecoder: responseDecoder,
      listFormat: listFormat,
    ),
  );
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
