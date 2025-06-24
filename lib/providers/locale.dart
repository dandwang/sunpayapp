import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../i18n/strings.g.dart';
import '../utils/logger.dart';
import 'shared_preferences.dart';

part 'locale.g.dart';

enum SupportedLanguageCode {
  zh,
  en,
  // vi,
  km;

  static SupportedLanguageCode named(String name) =>
      SupportedLanguageCode.values.byName(name);

  String get languageRegionCode => switch (this) {
    SupportedLanguageCode.zh => 'zh-CN',
    SupportedLanguageCode.en => 'en-US',
    // SupportedLanguageCode.vi => 'vi-VN',
    SupportedLanguageCode.km => 'km-KH',
  };
}

// language is two letters code set by our app
@riverpod
class Language extends _$Language {
  @override
  String? build() {
    logRef(ref, 'LanguageProvider');
    final langCode = ref.watch(sharedPrefsProvider).language;
    logger.d('LanguageProvider init $langCode');
    setLocaleSettings(langCode);
    return langCode;
  }

  void set(String? langCode) {
    state = langCode;
    ref.read(sharedPrefsProvider).saveLanguage(langCode);
    setLocaleSettings(langCode);
  }
}

@riverpod
Stream<AppLocale> locale(Ref ref) {
  logRef(ref, 'LocaleProvider');
  return LocaleSettings.getLocaleStream();
}

extension AppLocaleExtension on AppLocale {
  String get languageRegionCode =>
      SupportedLanguageCode.named(languageCode).languageRegionCode;
}

Future<void> setLocaleSettings(String? twoLettersLangCode) async {
  if (twoLettersLangCode == null) {
    await LocaleSettings.useDeviceLocale();
  } else {
    await LocaleSettings.setLocaleRaw(twoLettersLangCode);
  }
}
