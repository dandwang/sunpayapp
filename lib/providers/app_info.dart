import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:device_info_plus/device_info_plus.dart';

part 'app_info.g.dart';

@riverpod
PackageInfo appPackageInfo(Ref ref) => throw UnimplementedError();

@riverpod
BaseDeviceInfo deviceInfo(Ref ref) => throw UnimplementedError();

extension DeviceInfoExtension on BaseDeviceInfo {
  String get name {
    return Platform.isIOS ? data['name'] : data['manufacturer'];
  }
}
