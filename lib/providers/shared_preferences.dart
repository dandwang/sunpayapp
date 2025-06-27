import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preferences.g.dart';

const _accessTokenKey = 'accessToken';
const _languageKey = 'language';
const _pinCodeAuthTimeKey = 'pinCodeAuthTime';
const _pinCodeKey = 'piCode';
const _pinCodeLastSeenDateKey = 'pinCodeLastSeenDate';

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
}
