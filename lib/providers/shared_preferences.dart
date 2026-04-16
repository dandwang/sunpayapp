import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preferences.g.dart';

const _accessTokenKey = 'accessToken';
const _languageKey = 'language';
const _lifeHasNewKey = 'lifeHasNew';
const _pinCodeAuthTimeKey = 'pinCodeAuthTime';
const _pinCodeKey = 'piCode';
const _pinCodeLastSeenDateKey = 'pinCodeLastSeenDate';
const _localAuthSystemEnabledKey = 'localAuthSystemEnabled';
const _localAuthPatternKey = 'localAuthPattern';
const _backgroundLockLatencyKey = 'backgroundLockLatency';
const _readAppVersionsKey = 'readAppVersions';
const _currentEnvKey = 'currentEnv';
const _talkerEnabledKey = 'talkerEnabled';
const _lastConnectedApiBaseUrlKey = 'lastConnectedApiBaseUrl';
const _themeKey = 'themeKey';
const _nextThemeKey = 'nextThemeKey';
const _selectedThemeKey = 'selectedThemeKey';

@riverpod
SharedPreferencesWithCache sharedPrefs(Ref ref) => throw UnimplementedError();

extension SharedPreferencesWithCacheExtension on SharedPreferencesWithCache {
  // accessToken
  String? get accessToken => _stringValue(_accessTokenKey);
  Future<void> setAccessToken(String? value) =>
      _setStringValue(_accessTokenKey, value);

  // language
  String? get language => _stringValue(_languageKey);
  Future<void> setLanguage(String? value) =>
      _setStringValue(_languageKey, value);

  // 本地生活（new 标识）
  bool get lifeHasNew => _boolValue(_lifeHasNewKey) ?? true;
  Future<void> setLifeHasNew(bool value) =>
      _setBoolValue(_lifeHasNewKey, value);

  // pinCodeAuthTime
  Duration? get pinCodeAuthTime {
    final seconds = _intValue(_pinCodeAuthTimeKey);
    return seconds != null ? Duration(seconds: seconds) : null;
  }

  Future<void> setPinCodeAuthTime(Duration? value) =>
      _setIntValue(_pinCodeAuthTimeKey, value?.inSeconds);

  // pinCode
  String? get pinCode => _stringValue(_pinCodeKey);
  Future<void> setPinCode(String? value) => _setStringValue(_pinCodeKey, value);

  // pinCodeLastSeenDate
  String? get pinCodeLastSeenDate => _stringValue(_pinCodeLastSeenDateKey);
  Future<void> setPinCodeLastSeenDate(String? value) =>
      _setStringValue(_pinCodeLastSeenDateKey, value);

  // localAuthSystemEnabled
  bool? get localAuthSystemEnabled => _boolValue(_localAuthSystemEnabledKey);
  Future<void> setLocalAuthSystemEnabled(bool? value) =>
      _setBoolValue(_localAuthSystemEnabledKey, value);

  // localAuthPattern
  List<int>? get localAuthPattern =>
      _stringListValue(_localAuthPatternKey)?.map((x) => int.parse(x)).toList();
  Future<void> setLocalAuthPattern(List<int>? values) => _setStringListValue(
    _localAuthPatternKey,
    values?.map((x) => x.toString()).toList(),
  );

  // backgroundLockLatencyIndex
  int? get backgroundLockLatencyIndex => _intValue(_backgroundLockLatencyKey);
  Future<void> setBackgroundLockLatencyIndex(int? value) =>
      _setIntValue(_backgroundLockLatencyKey, value);

  // private
  String? _stringValue(String key) => getString(key);
  Future<void> _setStringValue(String key, String? value) =>
      value != null ? setString(key, value) : remove(key);

  int? _intValue(String key) => getInt(key);
  Future<void> _setIntValue(String key, int? value) =>
      value != null ? setInt(key, value) : remove(key);

  bool? _boolValue(String key) => getBool(key);
  Future<void> _setBoolValue(String key, bool? value) =>
      value != null ? setBool(key, value) : remove(key);

  List<String>? _stringListValue(String key) => getStringList(key);
  Future<void> _setStringListValue(String key, List<String>? value) =>
      value != null ? setStringList(key, value) : remove(key);

  // currentEnv (运行时环境)
  String? get currentEnv => getString(_currentEnvKey);
  Future<void> setCurrentEnv(String? value) =>
      value != null ? setString(_currentEnvKey, value) : remove(_currentEnvKey);

  // talkerEnabled (调试日志开关)
  bool get talkerEnabled => getBool(_talkerEnabledKey) ?? false;
  Future<void> setTalkerEnabled(bool value) =>
      setBool(_talkerEnabledKey, value);

  // readAppVersions
  List<String>? get readAppVersions => getStringList(_readAppVersionsKey);
  Future<void> addReadAppVersion(String version) async {
    final versions = getStringList(_readAppVersionsKey) ?? [];
    if (versions.contains(version)) return;
    versions.add(version);
    await setStringList(_readAppVersionsKey, versions);
  }

  // lastConnectedApiBaseUrl
  String? get lastConnectedApiBaseUrl =>
      _stringValue(_lastConnectedApiBaseUrlKey);
  Future<void> setLastConnectedApiBaseUrl(String? value) =>
      _setStringValue(_lastConnectedApiBaseUrlKey, value);

  /// 主题
  String? get theme => getString(_themeKey);
  Future<void> saveTheme(String? value) async {
    _setStringValue(_themeKey, value);
  }

  /// 下次启动时需要加载的主题
  String? get nextTheme => getString(_nextThemeKey);
  Future<void> saveNextTheme(String? value) async {
    _setStringValue(_nextThemeKey, value);
  }

  /// 是否已经选择过皮肤
  bool get selectedTheme => getBool(_selectedThemeKey) ?? false;
  Future<void> saveSelectedTheme(bool value) async {
    _setBoolValue(_selectedThemeKey, value);
  }
}
