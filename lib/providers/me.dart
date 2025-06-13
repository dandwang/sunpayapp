import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/models/apis.dart';
import 'package:sunpay/utils/globals.dart';

import '../models/user.dart';
import '../utils/logger.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import 'access_token.dart';
import 'apis.dart' show apiGetMeProvider, apiLoginProvider, apiSignupProvider;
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

  Future<void> signup(SignupParams params) async {
    try {
      state = const AsyncLoading();
      final accessToken = await ref.read(apiSignupProvider(params).future,);
      showToast(t.pinCodeTwice.signupSucceed);
      ref.read(routerProvider).goNamed(AppRoute.home.name);
      ref.read(accessTokenProvider.notifier).set(accessToken);
    } catch (e) {
      rethrow;
    } finally {
    }
  }

  Future<void> login(SigninParams params) async {
    try {
      state = const AsyncLoading();
      final accessToken = await ref.read(apiLoginProvider(params).future,);
      ref.read(routerProvider).goNamed(AppRoute.home.name);
      ref.read(accessTokenProvider.notifier).set(accessToken);
    } catch (e) {
      rethrow;
    } finally {
    }
  }

  Future<void> logout() async {
    // final confirmed =
    //     await showClosableDialog(
    //       titleText: t.providers.tips,
    //       contentText: t.providers.signOutTips,
    //       confirmButtonText: t.providers.confirm,
    //     );
    // if (confirmed ?? false) {
    //   try {
    //     await ref.read(apiLogoutProvider.future);
    //   } catch (e) {
    //     // allow user to logout anyway
    //   }
      // ref.read(equipmentIdProvider.notifier).clear();
      ref.read(routerProvider).goNamed(AppRoute.login.name);
      ref.read(accessTokenProvider.notifier).set(null);
      unlockScreen();
    // }
  }

  void reload() {
    logger.d('MeProvider reload');
    ref.invalidateSelf();
  }
}
