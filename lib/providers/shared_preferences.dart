import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  String? get accessToken => _readString(_accessTokenKey);
  Future<void> saveAccessToken(String? value) =>
      _saveString(_accessTokenKey, value);

  String? get language => _readString(_languageKey);
  Future<void> saveLanguage(String? value) => _saveString(_languageKey, value);

  Duration? get pinCodeAuthTime {
    final seconds = _readInt(_pinCodeAuthTimeKey);
    return seconds != null ? Duration(seconds: seconds) : null;
  }

  Future<void> savePinCodeAuthTime(Duration? value) =>
      _saveInt(_pinCodeAuthTimeKey, value?.inSeconds);

  String? get pinCode => _readString(_pinCodeKey);
  Future<void> savePinCode(String? value) => _saveString(_pinCodeKey, value);

  String? get pinCodeLastSeenDate => _readString(_pinCodeLastSeenDateKey);
  Future<void> savePinCodeLastSeenDate(String? value) =>
      _saveString(_pinCodeLastSeenDateKey, value);

  bool? get localAuthSystemEnabled => _readBool(_localAuthSystemEnabledKey);
  Future<void> setLocalAuthSystemEnabled(bool? value) =>
      _saveBool(_localAuthSystemEnabledKey, value);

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

  int? get backgroundLockLatencyIndex => _readInt(_backgroundLockLatencyKey);
  Future<void> saveBackgroundLockLatencyIndex(int? value) =>
      _saveInt(_backgroundLockLatencyKey, value);

  String? _readString(String key) => getString(key);
  Future<void> _saveString(String key, String? value) => switch (value) {
    final value? => setString(key, value),
    null => remove(key),
  };

  int? _readInt(String key) => getInt(key);
  Future<void> _saveInt(String key, int? value) => switch (value) {
    final value? => setInt(key, value),
    null => remove(key),
  };

  bool? _readBool(String key) => getBool(key);
  Future<void> _saveBool(String key, bool? value) => switch (value) {
    final value? => setBool(key, value),
    null => remove(key),
  };
}
