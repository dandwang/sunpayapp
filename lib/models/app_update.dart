import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pub_semver/pub_semver.dart';

import '../i18n/strings.g.dart';
import '../common/json_converters.dart';

part 'app_update.freezed.dart';
part 'app_update.g.dart';

enum AppUpdateType { no, can, must }

@freezed
abstract class AppUpdate with _$AppUpdate {
  const AppUpdate._();

  const factory AppUpdate({
    @JsonKey(name: 'client') required String platform,
    @JsonKey(name: 'version') required String latestVersion,
    String? downloadUrl,
    @BoolConverter() @JsonKey(name: 'isForce') required bool isForced,
    @JsonKey(name: 'forceUpdateVersion') required String forceUpdateRule,
    @JsonKey(name: 'enContent') required String en,
    @JsonKey(name: 'zhCnContent') required String zh,
    @JsonKey(name: 'khmContent') required String km,
    @JsonKey(name: 'viContent') required String vi,
  }) = _AppUpdate;

  factory AppUpdate.fromJson(Map<String, dynamic> json) =>
      _$AppUpdateFromJson(json);

  AppUpdateType updateType(String currentAppVersion) {
    if (_mustUpdate(currentAppVersion)) {
      return AppUpdateType.must;
    }
    if (_canUpdate(currentAppVersion)) {
      return AppUpdateType.can;
    }
    return AppUpdateType.no;
  }

  String get contentInLanguage {
    final languageCode = LocaleSettings.currentLocale.languageCode;
    switch (languageCode) {
      case 'en':
        return en;
      case 'zh':
        return zh;
      case 'km':
        return km;
      case 'vi':
        return vi;
      default:
        return '';
    }
  }

  List<String> get _forceUpdateVersions {
    return forceUpdateRule.split(',');
  }

  bool _mustUpdate(String currentAppVersion) {
    if (!isForced || !_canUpdate(currentAppVersion)) {
      return false;
    }
    if (_forceUpdateVersions.length == 1) {
      // update for app versions that less than or equal to forceUpdateVersion
      final forceUpdateVersion = _forceUpdateVersions.first;
      return Version.parse(currentAppVersion) <=
          Version.parse(forceUpdateVersion);
    } else {
      // update for app versions that specified in forceUpdateVersions
      for (final version in _forceUpdateVersions) {
        if (Version.parse(currentAppVersion) == Version.parse(version)) {
          return true;
        }
      }
      return false;
    }
  }

  bool _canUpdate(String currentAppVersion) {
    return Version.parse(currentAppVersion) < Version.parse(latestVersion);
  }
}

@freezed
abstract class AppVersion with _$AppVersion {
  const AppVersion._();

  const factory AppVersion({required String version, required bool unread}) =
      _AppVersion;

  factory AppVersion.fromJson(Map<String, dynamic> json) =>
      _$AppVersionFromJson(json);
}

@freezed
abstract class AppVersionUpdate with _$AppVersionUpdate {
  const AppVersionUpdate._();

  const factory AppVersionUpdate({
    AppUpdate? appUpdate,
    required AppUpdateType type,
    required bool unread,
  }) = _AppVersionUpdate;
}
