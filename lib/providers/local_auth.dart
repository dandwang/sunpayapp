import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:open_settings_plus/core/open_settings_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart'
    show SharedPreferencesWithCache;

import '../i18n/strings.g.dart';
import '../providers/router.dart';
import '../providers/shared_preferences.dart';
import '../utils/dialogs.dart';
import '../utils/logger.dart';
import '../utils/routes.dart';

part 'local_auth.g.dart';

enum LocalAuthType { system, pattern }

@riverpod
LocalAuthentication localAuth(Ref ref) {
  ref.onDispose(() {
    logger.d('LocalAuthenticationProvider: dispose');
  });
  logger.d('LocalAuthenticationProvider: init');
  return LocalAuthentication();
}

@riverpod
Future<bool> localAuthDeviceSupported(Ref ref) async {
  final auth = ref.watch(localAuthProvider);
  return auth.isDeviceSupported();
}

@riverpod
class LocalAuthSystemEnabled extends _$LocalAuthSystemEnabled {
  @override
  Future<bool> build() async {
    final isDeviceSupported = await ref.watch(
      localAuthDeviceSupportedProvider.future,
    );
    if (!isDeviceSupported) {
      return false;
    }
    return ref.read(sharedPrefsProvider).localAuthSystemEnabled ?? false;
  }

  Future<void> toggle() async {
    if (!state.hasValue) {
      return;
    }
    final enabled = state.requireValue;
    if (enabled) {
      set(false);
    } else {
      // turn it on
      final isDeviceSupported = await ref.read(
        localAuthDeviceSupportedProvider.future,
      );
      if (!isDeviceSupported) {
        _showGoSettingsDialog();
        return;
      }
      set(true);
    }
  }

  void set(bool value) {
    state = AsyncData(value);
    ref.read(sharedPrefsProvider).setLocalAuthSystemEnabled(value);
  }

  Future<void> _showGoSettingsDialog() async {
    final confirmed = await showAppDialog(
      titleText: t.common.tips,
      contentText: t.localAuth.enableSystemSettingsFirst,
      confirmButtonText: t.common.goSettings,
    );
    if (confirmed ?? false) {
      if (Platform.isIOS) {
        (OpenSettingsPlus.shared as OpenSettingsPlusIOS).faceIDAndPasscode();
      } else {
        (OpenSettingsPlus.shared as OpenSettingsPlusAndroid).biometricEnroll();
      }
    }
  }
}

@riverpod
class LocalAuthPatternEnabled extends _$LocalAuthPatternEnabled {
  @override
  bool build() {
    return ref.read(sharedPrefsProvider).localAuthPattern != null;
  }

  Future<void> toggle() async {
    if (state) {
      final confirmed = await showAppDialog(
        titleText: t.common.tips,
        confirmButtonText: t.common.close,
        contentText: t.localAuth.pattern.clear,
      );
      if (confirmed ?? false) {
        set(null);
      }
    } else {
      // turn it on
      final pattern = await ref
          .read(routerProvider)
          .pushNamed<List<int>>(AppRoute.setPatternLock.name);
      if (pattern != null) {
        //set pattern successfully
        set(pattern);
      }
    }
  }

  void set(List<int>? pattern) {
    final enabled = pattern != null;
    state = enabled;
    ref.read(sharedPrefsProvider).setLocalAuthPattern(pattern);
  }
}

@riverpod
Future<bool> appLockEnabled(Ref ref) async {
  final patternEnabled = ref.watch(localAuthPatternEnabledProvider);
  if (patternEnabled) return true;
  final systemEnabled = await ref.watch(localAuthSystemEnabledProvider.future);
  return systemEnabled;
}

@riverpod
class ShouldAuthOnHomePage extends _$ShouldAuthOnHomePage {
  @override
  bool build() {
    return true;
  }

  void set(bool value) {
    state = value;
  }
}

enum BackgroundLockLatency {
  first,
  second,
  third,
  fourth;

  factory BackgroundLockLatency.fromIndex(int index) {
    return BackgroundLockLatency.values.firstWhere((x) => x.index == index);
  }

  String get description => switch (this) {
    first => t.time.seconds(seconds: 5),
    second => t.time.seconds(seconds: 30),
    third => t.time.minutes(minutes: 1),
    fourth => t.time.minutes(minutes: 3),
  };

  Duration get duration => switch (this) {
    first => const Duration(seconds: 5),
    second => const Duration(seconds: 30),
    third => const Duration(minutes: 1),
    fourth => const Duration(minutes: 3),
  };
}

@riverpod
class BackgroundLockLatencyEnum extends _$BackgroundLockLatencyEnum {
  @override
  BackgroundLockLatency build() {
    try {
      final index = _prefs.backgroundLockLatencyIndex ?? 0;
      return BackgroundLockLatency.fromIndex(index);
    } catch (e) {
      return BackgroundLockLatency.first;
    }
  }

  void set(BackgroundLockLatency value) {
    _prefs.saveBackgroundLockLatencyIndex(value.index);
    state = value;
  }

  SharedPreferencesWithCache get _prefs => ref.read(sharedPrefsProvider);
}

@riverpod
Duration backgroundLockLatency(Ref ref) {
  final backgroundLockLatency = ref.watch(backgroundLockLatencyEnumProvider);
  return backgroundLockLatency.duration;
}
