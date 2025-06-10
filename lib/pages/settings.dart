import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/strings.g.dart';
import '../providers/app_info.dart';
import '../providers/me.dart';
import '../widgets/buttons.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packageInfo = ref.watch(appPackageInfoProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.me.settings)),
      body: SafeArea(
        child: Center(
          child: ListView(
            shrinkWrap: true,
            children: [
              const SizedBox(height: 60),
              Text(
                '${t.app.version} V${packageInfo.version}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ActionButton(
                text: t.user.logout,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                onPressed: () {
                  ref.read(meProvider.notifier).logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
