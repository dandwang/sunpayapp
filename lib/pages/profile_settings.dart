import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/me.dart';
import '../utils/routes.dart';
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
            _boxWrapper(
              child: ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  AppListTile(
                    titleText: '头像',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 40,
                          height: 40,
                          child: Avatar(user: me),
                        ),
                        const TileTrailingArrow(),
                      ],
                    ),
                    onTap: () {
                      context.pushNamed(AppRoute.editAvatar.name);
                    },
                  ),
                  _divider,
                  AppListTile(
                    titleText: '昵称',
                    trailingText: me?.nickname,
                    hasDetail: true,
                    onTap: () {
                      context.pushNamed(AppRoute.editNickname.name);
                    },
                  ),
                  _divider,
                  AppListTile(
                    titleText: '手机',
                    trailingText: me?.desensitizedPhoneNumber,
                    hasDetail: true,
                    onTap: () {
                      context.pushNamed(AppRoute.editPhoneNumber.name);
                    },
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
      const AppDivider(margin: EdgeInsets.symmetric(horizontal: 16));
}
