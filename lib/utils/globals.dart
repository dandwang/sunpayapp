import 'package:flutter/material.dart';
import 'package:flutter_app_lock/flutter_app_lock.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final appLockKey = GlobalKey<AppLockState>();
final patternLockPageKey = GlobalKey();

final isLockScreenMounted = patternLockPageKey.currentContext?.mounted ?? false;
unlockScreen() {
  try {
    if (isLockScreenMounted) {
      appLockKey.currentState?.didUnlock();
    }
  } catch (_) {
  }
}