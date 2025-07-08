import 'globals.dart';

bool get isLockScreenPageShowing =>
    lockScreenPageKey.currentContext?.mounted ?? false;

void setAppLockEnabled(bool enabled) =>
    appLockKey.currentState?.setEnabled(enabled);

// set lock latency requires lock is enabled, or it is no effect  
void setAppLockBackgroundLockLatency(Duration duration) =>
    appLockKey.currentState?.setBackgroundLockLatency(duration);

void unlockAppScreen() {
  try {
    if (isLockScreenPageShowing) {
      appLockKey.currentState?.didUnlock();
    }
  } catch (_) {}
}
