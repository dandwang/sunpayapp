import 'package:riverpod_annotation/riverpod_annotation.dart';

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
      return User.empty;
    }
    final me = await ref.read(apiGetMeProvider.future);
    logger.i('MeProvider init: $me');
    return me;
  }

  Future<void> signup({
    required String countryCode,
    required String phoneNumber,
    required String verificationCode,
    String? invitationCode,
  }) async {
    try {
      state = const AsyncLoading();
      showLoading();
      final accessToken = await ref.read(
        apiSignupProvider(
          countryCode: countryCode,
          phoneNumber: phoneNumber,
          verificationCode: verificationCode,
          invitationCode: invitationCode,
        ).future,
      );
      ref.read(routerProvider).goNamed(AppRoute.home.name);
      ref.read(accessTokenProvider.notifier).set(accessToken);
    } catch (e) {
      rethrow;
    } finally {
      hideLoading();
    }
  }

  Future<void> login({
    required String countryCode,
    required String phoneNumber,
    required String verificationCode,
  }) async {
    try {
      state = const AsyncLoading();
      showLoading();
      final accessToken = await ref.read(
        apiLoginProvider(
          countryCode: countryCode,
          phoneNumber: phoneNumber,
          verificationCode: verificationCode,
        ).future,
      );
      ref.read(routerProvider).goNamed(AppRoute.home.name);
      ref.read(accessTokenProvider.notifier).set(accessToken);
    } catch (e) {
      rethrow;
    } finally {
      hideLoading();
    }
  }

  // Future<void> logout() async {
  //   final confirmed =
  //       await showClosableDialog(
  //         titleText: t.providers.tips,
  //         contentText: t.providers.signOutTips,
  //         confirmButtonText: t.providers.confirm,
  //       );
  //   if (confirmed ?? false) {
  //     try {
  //       await ref.read(apiLogoutProvider.future);
  //     } catch (e) {
  //       // allow user to logout anyway
  //     }
  //     ref.read(equipmentIdProvider.notifier).clear();
  //     ref.read(accessTokenProvider.notifier).setAccessToken(null);
  //     ref.read(routerProvider).goNamed(AppRoute.login.name);
  //   }
  // }

  void reload() {
    logger.d('MeProvider reload');
    ref.invalidateSelf();
  }
}
