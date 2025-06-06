import 'dart:async';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jiffy/jiffy.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sunpay/models/user.dart';
import 'package:toastification/toastification.dart';
import 'package:collection/collection.dart';

import 'providers/app_info.dart';
import 'providers/locale.dart';
import 'providers/me.dart';
import 'providers/router.dart';
import 'providers/shared_preferences.dart';
import 'providers/theme.dart';
import 'utils/constants.dart';
import 'utils/logger.dart';
import 'utils/overlays.dart';
import 'widgets/overlays.dart';
import 'i18n/strings.g.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      runApp(
        ProviderScope(
          overrides: await _overrides(),
          child: TranslationProvider(
            child: _overlay(child: const ToastificationWrapper(child: _App())),
          ),
        ),
      );
    },
    (e, st) {
      final errorMessage = e is DioException ? '${e.message}' : '$e';
      logger.e(errorMessage);
      showToast(errorMessage, type: ToastType.error);
    },
  );
}

class _App extends ConsumerStatefulWidget {
  const _App();

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AppState();
}

class _AppState extends ConsumerState<_App> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {}
  }

  @override
  Widget build(BuildContext context) {
    // The following providers should be alive through the app lifecycle
    ref.listen(localeProvider, (_, asyncLocale) {
      if (asyncLocale.valueOrNull case final locale?) {
        Jiffy.setLocale(locale.languageCode);
        // Jiffy.setLocale('en_US');
      }
    });
    ref.watch(meProvider);

    return MaterialApp.router(
      title: appName,
      locale: TranslationProvider.of(context).flutterLocale,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      supportedLocales: SupportedLanguageCode.values.map((e) => Locale(e.name)),
      theme: ref.watch(themeProvider),
      routerConfig: ref.watch(routerProvider),
    );
  }
}

Widget _overlay({required Widget child}) => GlobalLoaderOverlay(
  overlayWidgetBuilder: (_) => const LoadingOverlay(),
  overlayColor: Colors.black26,
  duration: const Duration(milliseconds: 300),
  reverseDuration: const Duration(milliseconds: 300),
  child: child,
);

Future<List<Override>> _overrides() async {
  final overrides = <Override>[];

  final packageInfo = await PackageInfo.fromPlatform();
  overrides.add(appPackageInfoProvider.overrideWithValue(packageInfo));

  final plugin = DeviceInfoPlugin();
  final deviceInfo = await plugin.deviceInfo;
  if (kDebugMode) {
    logger.d('Device Info: $deviceInfo');
    logger.d('Device Name: ${deviceInfo.name}');
    logger.d(await getApplicationDocumentsDirectory());
  }
  overrides.add(deviceInfoProvider.overrideWithValue(deviceInfo));

  final sharedPrefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );
  if (kDebugMode) {
    // const expiredToken = 'OTFjZjRhMTktMzBhYS00MGEwLWI2NzMtYWY2ZGM2OTE2YTIx';
    // const token = 'NGRhYTBmZDMtMjAwMi00MGI1LWIyMjAtMzc3MDhhZWE4OTky';
    // await sharedPrefs.writeAccessToken(null);
    // await sharedPrefs.saveAccessToken(token);
  }
  overrides.add(sharedPrefsProvider.overrideWithValue(sharedPrefs));

  return overrides;
}
