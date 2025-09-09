import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../i18n/strings.g.dart';
import '../models/user.dart';
import '../utils/dialogs.dart';
import '../utils/local_auth.dart';
import '../utils/logger.dart';
import '../utils/routes.dart';
import 'access_token.dart';
import 'apis.dart';
import 'router.dart';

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
    final me = await ref.read(apiGetMeProvider.future);
    logger.i('MeProvider init: $me');
    return me;
  }

  Future<void> askToLogout(BuildContext context) async {
    final confirmed = await showAppDialog(
      context: context,
      titleText: t.common.tips,
      contentText: t.localAuth.pattern.tips.logout,
      confirmButtonText: t.common.confirm,
    );
    if (confirmed ?? false) {
      logout();
    }
  }

  Future<void> logout({String? reason}) async {
    ref.read(routerProvider).goNamed(AppRoute.login.name);
    ref
        .read(routerProvider)
        .goNamed(
          AppRoute.login.name,
          queryParameters: {
            if (reason != null) AppRouteQueryParameter.reason.name: reason,
          },
        );
    ref.read(accessTokenProvider.notifier).set(null);
    unlockScreen();
  }

  void setKycLevel(int kycLevel) async {
    final me = await future;
    if (me.kycLevel >= kycLevel) return;
    state = AsyncData(me.copyWith(kycLevel: kycLevel));
  }
}
