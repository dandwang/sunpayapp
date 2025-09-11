import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../i18n/strings.g.dart';
import '../utils/logger.dart';
import 'shared_preferences.dart';

part 'locale.g.dart';

// two-letter code
enum SupportedLanguage {
  zh,
  en,
  // vi,
  km;

  static SupportedLanguage fromName(String name) =>
      SupportedLanguage.values.byName(name);

  String get regionCode => switch (this) {
    SupportedLanguage.zh => 'zh-CN',
    SupportedLanguage.en => 'en-US',
    // SupportedLanguage.vi => 'vi-VN',
    SupportedLanguage.km => 'km-KH',
  };

  String get nativeDisplayName => switch (this) {
    SupportedLanguage.zh => '简体中文',
    SupportedLanguage.en => 'English',
    // SupportedLanguage.vi => 'Tiếng Việt',
    SupportedLanguage.km => 'ខ្មែរ',
  };

  String get localizedDisplayName => switch (this) {
    SupportedLanguage.zh => t.languageSettings.zh,
    SupportedLanguage.en => t.languageSettings.en,
    // SupportedLanguage.vi => t.languageSettings.vi,
    SupportedLanguage.km => t.languageSettings.km,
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
    return langCode;
  }

  void set(String? langCode) {
    state = langCode;
    ref.read(sharedPrefsProvider).saveLanguage(langCode);
  }
}

@riverpod
Stream<AppLocale> locale(Ref ref) {
  logRef(ref, 'LocaleProvider');
  final langCode = ref.watch(languageProvider);
  setLocaleSettings(langCode);
  return LocaleSettings.getLocaleStream();
}

extension AppLocaleExtension on AppLocale {
  String get languageRegionCode =>
      SupportedLanguage.fromName(languageCode).regionCode;
}

Future<void> setLocaleSettings(String? languageCode) async {
  if (languageCode != null) {
    await LocaleSettings.setLocaleRaw(languageCode);
  } else {
    await LocaleSettings.useDeviceLocale();
  }
}
