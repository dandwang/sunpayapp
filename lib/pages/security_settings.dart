import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/me.dart';
import '../widgets/tiles.dart';
import '../widgets/user.dart';
import '../widgets/wrappers.dart';

class SecuritySettingsPage extends ConsumerWidget {
  const SecuritySettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: Text('安全')),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            _boxWrapper(
              child: ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  AppListTile(
                    titleText: '更改登录密码',
                    hasDetail: true,
                    onTap: () {},
                  ),
                  _divider,
                  AppListTile(
                    titleText: '修改PIN码',
                    hasDetail: true,
                    onTap: () {},
                  ),
                  _divider,
                  AppListTile(
                    titleText: 'PIN过期时间',
                    trailingText: '3分钟',
                    hasDetail: true,
                    onTap: () {},
                  ),
                ],
              ),
            ),
            
          ],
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
