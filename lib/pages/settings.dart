import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lanton/models/app_update.dart';
import 'package:lanton/providers/app_env.dart';
import 'package:lanton/providers/app_update.dart';
import 'package:lanton/utils/colors.dart';
import 'package:lanton/utils/constants.dart';
import 'package:lanton/utils/dialogs.dart';
import 'package:lanton/widgets/dialogs.dart';
import 'package:lanton/widgets/tiles.dart';
import 'package:lanton/widgets/user.dart';

import '../i18n/strings.g.dart';
import '../providers/app_info.dart';
import '../providers/utils.dart';
import '../widgets/buttons.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packageInfo = ref.watch(appPackageInfoProvider);
    final appUpdateInfo = ref.watch(appUpdateProvider).value;
    final canUpdate =
        appUpdateInfo != null && appUpdateInfo.type != AppUpdateType.no;
    return Scaffold(
      appBar: AppBar(title: Text(t.me.settings)),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            if (!isEnvProd)
              AppListTile(
                title: const Text('当前环境'),
                trailing: MultiTapTrigger(
                  hitSlop: const EdgeInsets.only(left: 24, top: 12, bottom: 12),
                  onTrigger: () => showEnvironmentDialog(context),
                  child: Text(ref.watch(currentEnvProvider).toUpperCase()),
                ),
                onTap: () => showEnvironmentDialog(context),
              ),
            const SizedBox(height: 10),
            const AppDivider(),
            AppListTile(
              title: canUpdate
                  ? RichText(
                      text: TextSpan(
                        text: t.app.updateVersion,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                        ),
                        children: [
                          const WidgetSpan(
                            alignment: PlaceholderAlignment.top,
                            child: CircleAvatar(
                              backgroundColor: AppColors.red,
                              radius: 3,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Text(t.app.updateVersion),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('V${packageInfo.version}'),
                  if (canUpdate)
                    Container(
                      margin: const EdgeInsets.fromLTRB(4, 0, 0, 0),
                      padding: const EdgeInsets.only(left: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            t.app.updateAvailable,
                            style: const TextStyle(color: Colors.white),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_right,
                            size: 20,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    )
                  else
                    Text('(${t.app.upToDate})'),
                ],
              ),
              onTap: () {
                if (canUpdate) {
                  showAppUpdateDialog(appUpdateInfo: appUpdateInfo);
                }
              },
            ),
            const AppDivider(),
            const SizedBox(height: 80),
            ActionButton(
              text: t.user.logout,
              onPressed: () {
                ref.read(utilsProvider.notifier).askToLogout();
              },
            ),
          ],
        ),
      ),
    );
  }
}
