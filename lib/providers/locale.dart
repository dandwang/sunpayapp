import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../i18n/strings.g.dart';
import '../utils/logger.dart';
import 'shared_preferences.dart';

part 'locale.g.dart';

// language is two letters code set by our app
@riverpod 
class Language extends _$Language {
  @override
  String? build() {
    logRef(ref, 'LanguageProvider');
    return ref.watch(sharedPrefsProvider).language;
  }

  void set(String? language) {
    state = language;
    ref.read(sharedPrefsProvider).saveLanguage(language);
  }
}

@riverpod
Stream<AppLocale> locale(Ref ref) {
  logRef(ref, 'LocaleProvider');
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

Future<void> initLocaleSettings(String? twoLettersLangCode) async {
  if (twoLettersLangCode == null) {
    await LocaleSettings.useDeviceLocale();
  } else {
    await LocaleSettings.setLocaleRaw(twoLettersLangCode);
  }
}