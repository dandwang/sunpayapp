import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../i18n/strings.g.dart';
import '../utils/dialogs.dart';
import '../utils/local_auth.dart';
import '../utils/routes.dart';
import 'access_token.dart';
import 'router.dart';

part 'utils.g.dart';

@riverpod
class Utils extends _$Utils {
  @override
  void build() {}

  void logout({String? reason}) {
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

  Future<void> askToLogout() async {
    final confirmed = await showAppDialog(
      titleText: t.common.tips,
      contentText: t.localAuth.pattern.tips.logout,
      confirmButtonText: t.common.confirm,
    );
    if (confirmed ?? false) {
      logout();
    }
  }
}
