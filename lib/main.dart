import 'dart:async';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app_lock/flutter_app_lock.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/globals.dart';
import 'i18n/strings.g.dart';
import 'pages/pattern_lock.dart';
import 'providers/app_info.dart';
import 'providers/local_auth.dart';
import 'providers/locale.dart';
import 'providers/router.dart';
import 'providers/shared_preferences.dart';
import 'providers/theme.dart';
import 'utils/constants.dart';
import 'utils/local_auth.dart';
import 'utils/logger.dart';
import 'utils/overlays.dart';
import 'widgets/overlays.dart';

Future<void> main() async {
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    logger.e('Uncaught Exception: $error, stack: $stack');
    showErrorToast(error);
    return true;
  };
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: await _overrides(),
      child: TranslationProvider(child: _overlay(child: const _App())),
    ),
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

    ref.listenManual(appLockEnabledProvider, (_, asyncValue) async {
      logger.i('APP LISTEN appLockEnabledProvider ---> $asyncValue');
      if (asyncValue.isLoading || !asyncValue.hasValue) return;
      final enabled = asyncValue.requireValue;
      logger.i('app lock enabled $enabled');
      setLockScreenEnabled(enabled);
      if (!enabled) {
        // if we are in lock screen
        // and we have system auth enabled only
        // when user disables system auth out of app
        // we should unlock screen
        unlockScreen();
        // ref.read(meProvider.notifier).checkAppUpdate();
      }
    });

    ref.listenManual(backgroundLockLatencyProvider, (_, duration) {
      logger.i('APP LISTEN backgroundLockLatencyProvider ---> $duration');
      setLockScreenBackgroundLockLatency(duration);
    });

    // keep locale provider alive through the app life
    ref.listenManual(localeProvider, (_, __) {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      // get the latest local auth status
      ref.invalidate(localAuthProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(shouldAuthOnHomePageProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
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
      builder: EasyLoading.init(
        builder: (context, child) {
          return AppLock(
            key: appLockKey,
            builder: (_, __) => child!,
            lockScreenBuilder:
                (context) => MaterialApp(
                  home: PatternLockPage(key: patternLockPageKey),
                  theme: ref.watch(themeProvider),
                ),
            initiallyEnabled: false,
            initialBackgroundLockLatency: ref.read(
              backgroundLockLatencyProvider,
            ),
          );
        },
      ),
    );
  }
}

Widget _overlay({required Widget child}) => GlobalLoaderOverlay(
  overlayWidgetBuilder: (_) => const LoadingOverlay(),
  overlayColor: Colors.black38,
  duration: overlayAnimationDuration,
  reverseDuration: overlayAnimationDuration,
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
    // const token = 'OWY0NjBmOGUtZTk5Yi00NTU0LTk4MjEtZjY5MzlmYjI1ODFl';
    // await sharedPrefs.saveAccessToken(token);
  }
  overrides.add(sharedPrefsProvider.overrideWithValue(sharedPrefs));

  // set locale before any ui
  await setLocaleSettings(sharedPrefs.language);

  return overrides;
}
