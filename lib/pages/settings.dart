import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_info.dart';
import '../providers/me.dart';
import '../widgets/tiles.dart';
import '../widgets/user.dart';
import '../widgets/wrappers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    final packageInfo = ref.watch(appPackageInfoProvider);

    return Scaffold(
      appBar: AppBar(title: Text('设置')),
      body: SafeArea(
        child: Center(
          child: ListView(
            shrinkWrap: true,
            children: [
              const SizedBox(height: 60),
              Text('当前版本 V${packageInfo.version}', textAlign: TextAlign.center),
              FilledButton(onPressed: () {}, child: Text('logout')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _boxWrapper({required Widget child}) => BoxWrapper(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    child: child,
  );

  Widget get _divider =>
      AppDivider(margin: EdgeInsets.symmetric(horizontal: 16));
  Widget get _spacer => const SizedBox(height: 16);
}
