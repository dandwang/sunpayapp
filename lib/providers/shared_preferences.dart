import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preferences.g.dart';

const _accessTokenKey = 'accessToken';
const _languageKey = 'language';

@riverpod
SharedPreferencesWithCache sharedPrefs(Ref ref) => throw UnimplementedError();

extension SharedPreferencesWithCacheExtension on SharedPreferencesWithCache {
  String? get accessToken => _readString(_accessTokenKey);
  Future<void> saveAccessToken(String? value) =>
      _saveString(_accessTokenKey, value);

  String? get language => _readString(_languageKey);
  Future<void> saveLanguage(String? value) =>
      _saveString(_languageKey, value);

  String? _readString(String key) => getString(key);
  Future<void> _saveString(String key, String? value) => switch (value) {
    final value? => setString(key, value),
    null => remove(key),
  };
}
