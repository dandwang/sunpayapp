import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/utils/globals.dart';

import '../i18n/strings.g.dart';
import '../utils/logger.dart';
import 'shared_preferences.dart';

part 'pin_code_auth_type.g.dart';

enum PinCodeAuth {
  oneMinute,
  twoMinutes,
  threeMinutes;

  static PinCodeAuth? matched(Duration duration) {
    final seconds = duration.inSeconds;
    if (seconds == PinCodeAuth.oneMinute.duration.inSeconds) {
      return PinCodeAuth.oneMinute;
    }
    if (seconds == PinCodeAuth.twoMinutes.duration.inSeconds) {
      return PinCodeAuth.twoMinutes;
    }
    if (seconds == PinCodeAuth.threeMinutes.duration.inSeconds) {
      return PinCodeAuth.threeMinutes;
    }
    return null;
  }

  Duration get duration => switch (this) {
    PinCodeAuth.oneMinute => const Duration(minutes: 1),
    PinCodeAuth.twoMinutes => const Duration(minutes: 2),
    PinCodeAuth.threeMinutes => const Duration(minutes: 3),
  };

  String get description => switch (this) {
    PinCodeAuth.oneMinute => t.pin.authTime.first,
    PinCodeAuth.twoMinutes => t.pin.authTime.second,
    PinCodeAuth.threeMinutes => t.pin.authTime.third,
  };
}

@riverpod
class PinCodeAuthType extends _$PinCodeAuthType {
  @override
  PinCodeAuth build() {
    logRef(ref, 'PinCodeAuthTimeProvider');
    final duration = ref.watch(sharedPrefsProvider).pinCodeAuthTime;
    logger.d('PinCodeAuthTimeProvider init with: $duration');
    const defaultAuthType = PinCodeAuth.threeMinutes;
    if (duration == null) {
      appLockKey.currentState?.setBackgroundLockLatency(defaultAuthType.duration);
      return defaultAuthType;
    }
    final matchedAuthType = PinCodeAuth.matched(duration);
    final authType = matchedAuthType ?? defaultAuthType;
    appLockKey.currentState?.setBackgroundLockLatency(authType.duration);
    return authType;
  }

  void set(PinCodeAuth value) {
    state = value;
    appLockKey.currentState?.setBackgroundLockLatency(value.duration);
    ref.read(sharedPrefsProvider).savePinCodeAuthTime(value.duration);
  }
}
