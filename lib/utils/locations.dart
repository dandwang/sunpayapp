import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../i18n/strings.g.dart';
import 'dialogs.dart';

Future<Position?> getCurrentLocation({required bool shouldGetLocation}) async {
  bool serviceEnabled;
  LocationPermission permission;

  // Test if location services are enabled.
  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  debugPrint('serviceEnabled $serviceEnabled');
  if (!serviceEnabled) {
    // Location services are not enabled don't continue
    // accessing the position and request users of the
    // App to enable the location services.
    return Future.error(t.location.hintForDisabled);
  }

  permission = await Geolocator.checkPermission();
  debugPrint('permission $permission');
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    debugPrint('permission 2 $permission');
    if (permission == LocationPermission.denied) {
      // Permissions are denied, next time you could try
      // requesting permissions again (this is also where
      // Android's shouldShowRequestPermissionRationale
      // returned true. According to Android guidelines
      // your App should show an explanatory UI now.
      return Future.error(t.location.hintForDenied);
    }
  }

  if (permission == LocationPermission.deniedForever) {
    // Permissions are denied forever, handle appropriately.
    _showGoSettingsDialog();
    return Future.error('');
  }

  // When we reach here, permissions are granted and we can
  // continue accessing the position of the device.
  if (shouldGetLocation) {
    final position = await Geolocator.getCurrentPosition();
    debugPrint('position $position');
    return position;
  } else {
    return null;
  }
}

Future<void> _showGoSettingsDialog() async {
  final confirmed = await showAppDialog(
    titleText: t.common.tips,
    contentText: t.location.hintForGoSettings,
    confirmButtonText: t.common.goSettings,
  );
  if (confirmed ?? false) {
    AppSettings.openAppSettings();
  }
}
