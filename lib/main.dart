import 'dart:async';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app_lock/flutter_app_lock.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sunpay/pages/pin_code_verify.dart';
import 'package:sunpay/providers/pin_code_auth_type.dart';
import 'package:sunpay/utils/globals.dart';
import 'package:toastification/toastification.dart';

import 'i18n/strings.g.dart';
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

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    runApp(
      ProviderScope(
        overrides: await _overrides(),
        child: TranslationProvider(
          child: _overlay(child: const ToastificationWrapper(child: _App())),
        ),
      ),
    );
  }, (e, _) => showErrorToast(e));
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
        logger.i('locale => $locale');
        // Jiffy.setLocale(locale.languageCode);
        // Jiffy.setLocale('en_US');
      }
    });
    ref.listen(meProvider, (_, userFuture) async {
      final user = userFuture.valueOrNull;
      final isRegisted = user?.isRegistered ?? false;
      appLockKey.currentState?.setEnabled(isRegisted);
      if (!isRegisted) {
        unlockScreen();
      }
    });
    ref.watch(pinCodeAuthTypeProvider);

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
      builder: (_, child) {
        return AppLock(
          key: appLockKey,
          builder: (_, __) => child!,
          lockScreenBuilder: (context) {
            return MaterialApp(
              home: PinCodeVerifyView(
                key: patternLockPageKey,
                contentView: const DefaultPinCodeContentView(),
                force: true,
              ),
              theme: ref.watch(themeProvider),
            );
          },
          initiallyEnabled: false,
          initialBackgroundLockLatency: const Duration(minutes: 1),
        );
      },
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
    // const expiredToken = 'OTFjZjRhMTktMzBhYS00MGEwLWI2NzMtYWY2ZGM2OTE2YTIx';
    // const token = 'YjZjYTBlNjctZjI4MS00MjE3LTgzY2ItMWFjZWYxMTI0OGE3';
    // await sharedPrefs.writeAccessToken(null);
    // await sharedPrefs.saveAccessToken(token);
  }
  overrides.add(sharedPrefsProvider.overrideWithValue(sharedPrefs));

  return overrides;
}
