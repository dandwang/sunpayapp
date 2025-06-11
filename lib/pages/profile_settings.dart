import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../common/utils/text.dart';
import '../i18n/strings.g.dart';
import '../providers/me.dart';
import '../utils/colors.dart';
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
      appBar: AppBar(title: Text(t.user.profile)),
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
                    titleText: t.user.avatar,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OvalAvatar(user: me, width: 40, height: 40),
                        const TileTrailingArrow(),
                      ],
                    ),
                    onTap: () {
                      context.pushNamed(AppRoute.changeAvatar.name);
                    },
                  ),
                  _divider,
                  AppLeftRightRow(
                    left: makeText(
                      t.user.nickname,
                      size: AppFontSize.mediumLarge,
                    ),
                    right: Row(
                      children: [
                        Expanded(
                          child: Text(
                            me?.nickname ?? '',
                            style: makeTextStyle(fontSize: 13),
                            textAlign: TextAlign.right,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const TileTrailingArrow(),
                      ],
                    ),
                    onTap:
                        () => context.pushNamed(AppRoute.changeNickname.name),
                  ),
                  _divider,
                  AppListTile(
                    titleText: t.phone.self,
                    trailingText: me?.desensitizedPhoneNumber,
                    hasDetail: true,
                    onTap: () {
                      context.pushNamed(AppRoute.phoneNumber.name);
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
