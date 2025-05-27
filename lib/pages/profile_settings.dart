import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/me.dart';
import '../widgets/tiles.dart';
import '../widgets/user.dart';
import '../widgets/wrappers.dart';

class ProfileSettingsPage extends ConsumerWidget {
  const ProfileSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('个人资料')),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: SizedBox(width: 60, height: 60, child: Avatar()),
              title: Text(me?.nickname ?? ''),
              trailing: TileDetailArrow(),
            ),
            _spacer,
            _boxWrapper(
              child: ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  AppListTile(
                    leadingImage: 'assets/me_security.png',
                    titleText: '安全中心',
                    hasDetail: true,
                    onTap: () {},
                  ),
                  _divider,
                  AppListTile(
                    leadingImage: 'assets/me_kyc.png',
                    titleText: '实名认证',
                    hasDetail: true,
                    onTap: () {},
                  ),
                ],
              ),
            ),
            _spacer,
            _boxWrapper(
              child: ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  AppListTile(
                    leadingImage: 'assets/me_language.png',
                    titleText: '语言',
                    hasDetail: true,
                    onTap: () {},
                  ),
                  _divider,
                  AppListTile(
                    leadingImage: 'assets/me_contact_us.png',
                    titleText: '联系我们',
                    hasDetail: true,
                    onTap: () {},
                  ),
                ],
              ),
            ),
            _spacer,
            _boxWrapper(
              child: ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  AppListTile(
                    leadingImage: 'assets/me_settings.png',
                    titleText: '设置',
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
