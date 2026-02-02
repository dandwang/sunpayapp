import 'package:lanton/providers/router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n/strings.g.dart';
import '../models/user.dart';
import '../utils/logger.dart';
import 'access_token.dart';
import 'apis.dart';
import 'locale.dart';

part 'me.g.dart';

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
}
