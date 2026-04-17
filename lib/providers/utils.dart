import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../i18n/strings.g.dart';
import '../modules/internal_message/apis.dart';
import '../modules/internal_message/models.dart';
import '../modules/internal_message/providers.dart';
import '../utils/dialogs.dart';
import '../utils/local_auth.dart';
import '../utils/routes.dart';
import 'access_token.dart';
import 'router.dart';
import '/modules/theme/providers.dart';
import '/providers/shared_preferences.dart';
import '/utils/colors.dart';

part 'utils.g.dart';

@riverpod
class Utils extends _$Utils {
  @override
  void build() {}

  void logout({String? reason}) {
    _clearThemeData();
    ref
        .read(routerProvider)
        .goNamed(
          AppRoute.login.name,
          queryParameters: {
            AppRouteQueryParameter.reason.name: ?reason,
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

  void _clearThemeData() {
    final todo = ref.read(appThemeProvider.notifier);
    todo.switchTo(
      null,
      willChange: (_, after) {
        ref.read(sharedPrefsProvider).saveTheme(null);
        AppColors.primary = after.colorScheme.primary;
      },
      changed: (_) {
        ref.read(sharedPrefsProvider).saveSelectedTheme(false);
        ref.read(sharedPrefsProvider).saveNextTheme(null);
      }
    );
  }

  void reloadWebView(InAppWebViewController? controller) {
    // if (!Platform.isIOS) return;
    // final version = ref.read(deviceInfoProvider).systemVersion;
    // final splitVersions = version.split('.');
    // if (splitVersions.isEmpty) return;
    // final major = int.tryParse(splitVersions.first);
    // if (major == null) return;
    // if (major >= 26) {
    //   controller?.reload();
    // }
  }

  Future<void> markNotesAsRead({
    int? transactionFirstId,
    required int transactionUnreadCount,
    int? systemFirstId,
    required int systemUnreadCount,
  }) async {
    if (transactionFirstId != null && transactionUnreadCount > 0) {
      await ref.read(
        apiNoteMarkBatchAsReadProvider(
          type: NoteType.TRANSACTION_NOTIFICATION,
          noteId: transactionFirstId,
        ).future,
      );
    }
    if (systemFirstId != null && systemUnreadCount > 0) {
      await ref.read(
        apiNoteMarkBatchAsReadProvider(
          type: NoteType.SYSTEM_NOTIFICATION,
          noteId: systemFirstId,
        ).future,
      );
    }
    ref.invalidate(unreadNoteListProvider);
  }
}
