import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/strings.g.dart';
import '../providers/local_auth.dart';
import 'globals.dart';
import 'logger.dart';

Future<void> authenticateLocally(WidgetRef ref) async {
  try {
    final auth = ref.read(localAuthProvider);
    // NOTE: DO NOT use AuthenticationOptions(stickyAuth: true)
    // this will cause loop auth when using passcode
    final authenticated = await auth.authenticate(
      localizedReason: t.localAuth.reason,
    );
    if (authenticated) {
      unlockScreen();
    }
  } catch (e) {
    logger.i('AUTHENTICATE ERROR: $e');
  }
}

void setLockScreenEnabled(bool enabled) {
  appLockKey.currentState!.setEnabled(enabled);
}

void setLockScreenBackgroundLockLatency(Duration duration) {
  appLockKey.currentState!.setBackgroundLockLatency(duration);
}

Future<void> lockScreen() async {
  await appLockKey.currentState!.showLockScreen();
}

void unlockScreen() {
  try {
    if (isLockScreenShowing) {
      appLockKey.currentState?.didUnlock();
    }
  } catch (_) {}
}

bool get isLockScreenShowing =>
    patternLockPageKey.currentContext?.mounted ?? false;
