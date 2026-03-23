import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/app_update.dart';
import 'apis.dart';
import 'app_info.dart';
import 'shared_preferences.dart';

part 'app_update.g.dart';

@Riverpod(name: 'appUpdateProvider')
class AppUpdateNotifier extends _$AppUpdateNotifier {
  @override
  Future<AppVersionUpdate> build() async {
    final appUpdate = await ref.watch(apiGetAppUpdateProvider.future);
    if (appUpdate == null) {
      return const AppVersionUpdate(type: AppUpdateType.no, unread: false);
    }
    final appCurrentVersion = ref.read(appPackageInfoProvider).version;
    final appUpdateType = appUpdate.updateType(appCurrentVersion);
    var unread = appUpdateType != AppUpdateType.no;
    final prefs = ref.read(sharedPrefsProvider);
    for (final readVersion in prefs.readAppVersions ?? []) {
      if (readVersion == appUpdate.latestVersion) {
        unread = false;
      }
    }

    return AppVersionUpdate(
      appUpdate: appUpdate,
      type: appUpdateType,
      unread: unread,
    );
  }

  void reload() {
    ref.invalidate(apiGetAppUpdateProvider);
  }

  Future<void> read() async {
    await future;
    final latestVersion = state.value?.appUpdate?.latestVersion;
    if (latestVersion == null) return;
    final prefs = ref.read(sharedPrefsProvider);
    final readVersions = prefs.readAppVersions ?? [];
    if (!readVersions.contains(latestVersion)) {
      await prefs.addReadAppVersion(latestVersion);
      ref.invalidateSelf();
    }
  }
}
