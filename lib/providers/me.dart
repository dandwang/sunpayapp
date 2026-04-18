import 'dart:convert';
import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n/strings.g.dart';
import '../models/user.dart';
import '../utils/logger.dart';
import 'access_token.dart';
import 'apis.dart';
import 'locale.dart';
import 'router.dart';
import './shared_preferences.dart';
import '/modules/theme/models.dart';
import '/modules/theme/utils.dart';

part 'me.g.dart';

bool _downloadedTheme = false;
bool _downloading = false;

@riverpod
class Me extends _$Me {
  @override
  Future<User> build() async {
    logRef(ref, 'MeProvider');
    final accessToken = ref.watch(accessTokenProvider);
    if (accessToken == null) {
      logger.i('MeProvider init with empty user');
      return User.dummy;
    }
    final me = await ref.watch(apiGetMeProvider.future);
    logger.i('MeProvider init: $me');
    if (pendingDeepLink case final uri?) {
      launchUrl(uri);
      pendingDeepLink = null;
    }
    await _doWithMe(me);
    _downloadNextTheme(me);
    return me;
  }

  void reload() {
    logger.i('MeProvider: reload');
    ref.invalidate(apiGetMeProvider);
  }

  void setKycLevel(int kycLevel) async {
    final me = await future;
    if (me.kycLevel >= kycLevel) return;
    state = AsyncData(me.copyWith(kycLevel: kycLevel));
  }

  Future<void> _doWithMe(User me) async {
    // pass language to server
    ref.read(
      apiUpdateLanguageProvider(
        languageRegionCode: LocaleSettings.currentLocale.languageRegionCode,
      ),
    );
  }

  /// 后台下载当前VIP等级的皮肤
  Future<void> _downloadNextTheme(User me) async {
    if (ref.read(sharedPrefsProvider).selectedTheme) {
      _checkSelectedTheme();
      return;
    }
    if (_downloadedTheme) return;
    if (_downloading) return;
    try {
      final defaultTheme = await _getDefaultTheme();
      if (defaultTheme == null) {
        final themeJson = json.encode(AppThemeItem.system.toJson());
        ref.read(sharedPrefsProvider).saveNextTheme(themeJson);
        return;
      }
      _downloadedTheme = await ThemeHelper.shared.exists(defaultTheme.code!);
      if (!_downloadedTheme) {
        _downloading = true;
        await ThemeHelper.shared.download(
          url: defaultTheme.linkUrl,
          code: defaultTheme.code!,
        );
        _downloading = false;
        _downloadedTheme = true;
        final themeJson = json.encode(defaultTheme.toJson());
        ref.read(sharedPrefsProvider).saveNextTheme(themeJson);
      }
    } catch (_) {
      // ignore error
      _downloading = false;
    }
  }

  Future<void> _checkSelectedTheme() async {
    try {
      final selectedThemeStr = ref.read(sharedPrefsProvider).theme;
      if (selectedThemeStr == null) return;
      final selectedTheme = AppThemeItem.fromJson(
        json.decode(selectedThemeStr),
      );
      final themes = await ref.read(apiGetAvailableThemesProvider.future);
      final selectedThemeExists = themes.any(
        (e) => e.code == selectedTheme.code,
      );
      if (selectedThemeExists) return;
      // clear saved theme
      ref.read(sharedPrefsProvider).saveTheme(null);
    } catch (_) {}
  }

  Future<AppThemeItem?> _getDefaultTheme() async {
    final themes = await ref.read(apiGetAvailableThemesProvider.future);
    if (themes.isEmpty) {
      return null;
    }
    final defaultTheme = themes.firstWhereOrNull((e) => e.isDefault);
    if (defaultTheme != null) {
      return defaultTheme;
    }
    if (themes.length == 1) {
      return themes[0];
    }
    return null;
  }
}
