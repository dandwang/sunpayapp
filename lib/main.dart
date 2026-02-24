import 'dart:async';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app_lock/flutter_app_lock.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lanton/common/extensions/async_value.dart';
import 'package:lanton/providers/app_update.dart';
import 'package:lanton/providers/utils.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart' show ToastificationWrapper;

import '../utils/globals.dart';
import 'i18n/strings.g.dart';
import 'pages/pattern_lock.dart';
import 'pages/splash_screen.dart';
import 'providers/apis.dart';
import 'providers/app_env.dart';
import 'providers/app_info.dart';
import 'providers/local_auth.dart';
import 'providers/locale.dart';
import 'providers/router.dart';
import 'providers/shared_preferences.dart';
import 'providers/talker.dart';
import 'providers/theme.dart';
import 'utils/constants.dart';
import 'utils/local_auth.dart';
import 'utils/logger.dart';
import 'utils/overlays.dart';
import 'package:talker_flutter/talker_flutter.dart';

Future<void> main() async {
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    logger.e('Uncaught Exception: $error, stack: $stack');
    if (kDebugMode) showErrorToast(error);
    return true;
  };
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: await _overrides(),
      retry: (count, error) {
        if (count > 3) return null;
        return Duration(seconds: count * 2);
      },
      child: TranslationProvider(
        child: const ToastificationWrapper(child: _App()),
      ),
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

    Future(() {
      showOverlay(const SplashScreenPage());
    });

    ref.listenManual(appLockEnabledProvider, (_, asyncValue) async {
      if (asyncValue.isLoading || !asyncValue.hasValue) return;
      final enabled = asyncValue.requireValue;
      setLockScreenEnabled(enabled);
      if (!enabled) {
        // if we are in lock screen
        // and we have system auth enabled only
        // when user disables system auth out of app
        // we should unlock screen
        unlockScreen();
        // ref.read(meProvider.notifier).checkAppUpdate();
        ref.read(appUpdateProvider.notifier).reload();
      }
    });

    ref.listenManual(backgroundLockLatencyProvider, (_, duration) {
      setLockScreenBackgroundLockLatency(duration);
    });

    // keep locale provider alive through the app life
    ref.listenManual(localeProvider, (_, asyncValue) {
      if (!asyncValue.ready) return;
      final languageRegionCode =
          LocaleSettings.currentLocale.languageRegionCode;
      ref.read(
        apiUpdateLanguageProvider(languageRegionCode: languageRegionCode),
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      if (!isLockScreenShowing) {
        ref.read(appUpdateProvider.notifier).reload();
      }

      // get the latest local auth status
      ref.invalidate(localAuthProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(utilsProvider);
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
      supportedLocales: SupportedLanguage.values.map((e) => Locale(e.name)),
      theme: ref.watch(themeProvider),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => AppLock(
        key: appLockKey,
        builder: (_, _) => Stack(
          clipBehavior: Clip.none,
          children: [
            child!,
            Consumer(
              builder: (ctx, ref, _) {
                if (isEnvProd) return const SizedBox.shrink();
                if (!ref.watch(talkerEnabledProvider)) {
                  return const SizedBox.shrink();
                }
                return Positioned(
                  right: 16,
                  bottom: 100,
                  child: FloatingActionButton.small(
                    heroTag: null,
                    onPressed: () {
                      rootNavigatorKey.currentState?.push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              TalkerScreen(talker: ref.read(talkerProvider)),
                        ),
                      );
                    },
                    child: const Icon(Icons.bug_report),
                  ),
                );
              },
            ),
          ],
        ),
        lockScreenBuilder: (context) => MaterialApp(
          home: PatternLockPage(key: patternLockPageKey),
          theme: ref.watch(themeProvider),
        ),
        initiallyEnabled: false,
        initialBackgroundLockLatency: ref.read(backgroundLockLatencyProvider),
      ),
    );
  }
}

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
    // const token = 'ZDg3YTBlYWQtOWZkYS00MGVmLTlmYmItOThhNGZmNjIyOTYx';
    // await sharedPrefs.setAccessToken(token);
  }
  overrides.add(sharedPrefsProvider.overrideWithValue(sharedPrefs));

  // set locale before any ui
  await setLocaleSettings(sharedPrefs.language);

  return overrides;
}
