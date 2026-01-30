import 'dart:io';

import 'package:android_id/android_id.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_info.g.dart';

@riverpod
PackageInfo appPackageInfo(Ref ref) => throw UnimplementedError();

@riverpod
BaseDeviceInfo deviceInfo(Ref ref) => throw UnimplementedError();

extension DeviceInfoExtension on BaseDeviceInfo {
  String get name {
    if (Platform.isIOS) {
      final info = this as IosDeviceInfo;
      return info.name;
    } else {
      final info = this as AndroidDeviceInfo;
      return info.manufacturer;
    }
  }

  Future<String?> get id async {
    if (Platform.isIOS) {
      final info = this as IosDeviceInfo;
      return info.identifierForVendor;
    } else {
      final androidId = await const AndroidId().getId();
      return androidId;
    }
  }

  String get systemVersion {
    if (Platform.isIOS) {
      final info = this as IosDeviceInfo;
      return info.systemVersion;
    } else {
      final info = this as AndroidDeviceInfo;
      return info.version.release;
    }
  }
}
