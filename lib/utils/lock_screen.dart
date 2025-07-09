import 'globals.dart';

bool get isLockScreenPageShowing =>
    lockScreenPageKey.currentContext?.mounted ?? false;

void setAppLockEnabled(bool enabled) =>
    appLockKey.currentState?.setEnabled(enabled);

// NOTE：if setAppLockBackgroundLockLatency then setAppLockEnabled(true)
// the latency will NOT be remembered
void setAppLockBackgroundLockLatency(Duration duration) =>
    appLockKey.currentState?.setBackgroundLockLatency(duration);

void unlockAppScreen() {
  try {
    if (isLockScreenPageShowing) {
      appLockKey.currentState?.didUnlock();
    }
  } catch (_) {}
}
