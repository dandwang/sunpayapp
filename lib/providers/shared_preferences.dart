import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preferences.g.dart';

const _accessTokenKey = 'accessToken';
const _languageKey = 'language';
const _pinCodeAuthTimeKey = 'pinCodeAuthTime';
const _pinCodeKey = 'piCode';
const _pinCodeLastSeenDateKey = 'pinCodeLastSeenDate';
const _localAuthSystemEnabledKey = 'localAuthSystemEnabled';
const _localAuthPatternKey = 'localAuthPattern';
const _backgroundLockLatencyKey = 'backgroundLockLatency';

@riverpod
SharedPreferencesWithCache sharedPrefs(Ref ref) => throw UnimplementedError();

extension SharedPreferencesWithCacheExtension on SharedPreferencesWithCache {
  String? get accessToken => _stringValue(_accessTokenKey);
  Future<void> setAccessToken(String? value) =>
      _setStringValue(_accessTokenKey, value);

  String? get language => _stringValue(_languageKey);
  Future<void> setLanguage(String? value) =>
      _setStringValue(_languageKey, value);

  Duration? get pinCodeAuthTime {
    final seconds = _intValue(_pinCodeAuthTimeKey);
    return seconds != null ? Duration(seconds: seconds) : null;
  }

  Future<void> setPinCodeAuthTime(Duration? value) =>
      _setIntValue(_pinCodeAuthTimeKey, value?.inSeconds);

  String? get pinCode => _stringValue(_pinCodeKey);
  Future<void> setPinCode(String? value) => _setStringValue(_pinCodeKey, value);

  String? get pinCodeLastSeenDate => _stringValue(_pinCodeLastSeenDateKey);
  Future<void> setPinCodeLastSeenDate(String? value) =>
      _setStringValue(_pinCodeLastSeenDateKey, value);

  bool? get localAuthSystemEnabled => _boolValue(_localAuthSystemEnabledKey);
  Future<void> setLocalAuthSystemEnabled(bool? value) =>
      _setBoolValue(_localAuthSystemEnabledKey, value);

  List<int>? get localAuthPattern {
    final list = getStringList(_localAuthPatternKey);
    return list?.map((x) => int.parse(x)).toList();
  }

  Future<void> setLocalAuthPattern(List<int>? values) async {
    if (values != null) {
      final list = values.map((x) => x.toString()).toList();
      await setStringList(_localAuthPatternKey, list);
    } else {
      await remove(_localAuthPatternKey);
    }
  }

  int? get backgroundLockLatencyIndex => _intValue(_backgroundLockLatencyKey);
  Future<void> setBackgroundLockLatencyIndex(int? value) =>
      _setIntValue(_backgroundLockLatencyKey, value);

  String? _stringValue(String key) => getString(key);
  Future<void> _setStringValue(String key, String? value) => switch (value) {
    final value? => setString(key, value),
    null => remove(key),
  };

  int? _intValue(String key) => getInt(key);
  Future<void> _setIntValue(String key, int? value) => switch (value) {
    final value? => setInt(key, value),
    null => remove(key),
  };

  bool? _boolValue(String key) => getBool(key);
  Future<void> _setBoolValue(String key, bool? value) => switch (value) {
    final value? => setBool(key, value),
    null => remove(key),
  };
}
