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

import '../pages/pin_code_verify.dart';
import '../providers/pin_code_auth_type.dart';
import '../utils/globals.dart';
import 'i18n/strings.g.dart';
import 'providers/app_info.dart';
import 'providers/locale.dart';
import 'providers/me.dart';
import 'providers/router.dart';
import 'providers/shared_preferences.dart';
import 'providers/theme.dart';
import 'utils/constants.dart';
import 'utils/lock_screen.dart';
import 'utils/logger.dart';
import 'utils/overlays.dart';
import 'widgets/overlays.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      runApp(
        ProviderScope(
          overrides: await _overrides(),
          child: TranslationProvider(child: _overlay(child: const _App())),
        ),
      );
    },
    (e, st) {
      logger.e('Global Exception Handler: ${e.runtimeType}, e: $e, st: $st');
      showErrorToast(e);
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

    ref.listenManual(meProvider, (_, asyncMe) {
      final me = asyncMe.valueOrNull;
      logger.i('APP LISTEN ME --- >>> $me');
      final enabled = me?.isRegisteredUser ?? false;
      setAppLockEnabled(enabled);
      if (enabled) {
        final pinCodeAuth = ref.read(pinCodeAuthTypeProvider);
        setAppLockBackgroundLockLatency(pinCodeAuth.duration);
      } else {
        unlockAppScreen();
      }
    }, fireImmediately: true);

    ref.listenManual(pinCodeAuthTypeProvider, (_, pinCodeAuth) {
      logger.i('APP LISTEN PINCODEAUTH --- >>> $pinCodeAuth');
      setAppLockBackgroundLockLatency(pinCodeAuth.duration);
    }, fireImmediately: true);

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
    if (state == AppLifecycleState.resumed) {}
  }

  @override
  Widget build(BuildContext context) {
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
            lockScreenBuilder: (context) {
              return MaterialApp(
                home: PinCodeVerifyPage(
                  key: lockScreenPageKey,
                  contentView: const DefaultPinCodeContentView(),
                  force: true,
                ),
                theme: ref.watch(themeProvider),
              );
            },
            initiallyEnabled: false,
            initialBackgroundLockLatency: const Duration(minutes: 3),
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
