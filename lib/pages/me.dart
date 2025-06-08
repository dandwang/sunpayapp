import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/pages/kyc.dart';

import '../common/utils/text.dart';
import '../providers/me.dart';
import '../utils/routes.dart';
import '../utils/sheets.dart';
import '../widgets/sheets.dart';
import '../widgets/tiles.dart';
import '../widgets/user.dart';
import '../widgets/wrappers.dart';

class MePage extends ConsumerWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: GestureDetector(
                onTap: () => context.pushNamed(AppRoute.profileSettings.name),
                child: Row(
                  spacing: 10,
                  children: [
                    OvalAvatar(user: me, width: 60, height: 60),
                    Expanded(
                      child: makeText(
                        me?.nickname ?? '',
                        fontSize: 20,
                        weight: AppFontWeight.medium,
                      ),
                    ),
                    const TileTrailingArrow(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _boxWrapper(
              child: ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  AppListTile(
                    leadingImage: 'assets/me_security.png',
                    titleText: '安全中心',
                    hasDetail: true,
                    onTap: () {
                      context.pushNamed(AppRoute.securitySettings.name);
                    },
                  ),
                  _divider,
                  AppListTile(
                    leadingImage: 'assets/me_kyc.png',
                    titleText: '实名认证',
                    hasDetail: true,
                    onTap: () {
                      showKycAuth(context);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _boxWrapper(
              child: ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  AppListTile(
                    leadingImage: 'assets/me_language.png',
                    titleText: '语言',
                    hasDetail: true,
                    onTap: () {
                      context.pushNamed(AppRoute.languageSettings.name);
                    },
                  ),
                  _divider,
                  AppListTile(
                    leadingImage: 'assets/me_contact_us.png',
                    titleText: '联系我们',
                    hasDetail: true,
                    onTap: () {
                      showAppSheet(
                        ref.context,
                        builder: (_) => const ContactUsSheet(),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _boxWrapper(
              child: ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  AppListTile(
                    leadingImage: 'assets/me_settings.png',
                    titleText: '设置',
                    hasDetail: true,
                    onTap: () {
                      context.pushNamed(AppRoute.settings.name);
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
