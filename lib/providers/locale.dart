import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../i18n/strings.g.dart';
import '../utils/logger.dart';
import 'shared_preferences.dart';

part 'locale.g.dart';

@riverpod
class Language extends _$Language {
  @override
  String? build() {
    logRef(ref, 'LanguageProvider');
    final language = ref.watch(sharedPrefsProvider).language;
    return language;
  }

  void set(String? language) {
    state = language;
    // ref.invalidate(apiGetCountryListProvider);
    ref.read(sharedPrefsProvider).saveLanguage(language);
  }
}

@riverpod
Stream<AppLocale> locale(Ref ref) {
  logRef(ref, 'LocaleProvider');
  final language = ref.watch(languageProvider);
  if (language == null) {
    LocaleSettings.useDeviceLocale();
  } else {
    LocaleSettings.setLocaleRaw(language);
  }
  return LocaleSettings.getLocaleStream();
}

extension AppLocaleExtension on AppLocale {
  String get languageRegionCode => switch (languageCode) {
    'en' => 'en-US',
    'km' => 'km-KH',
    'vi' => 'vi-VN',
    _ => 'zh-CN',
  };
}
