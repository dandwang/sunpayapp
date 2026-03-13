import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lanton/providers/apis.dart';
import 'package:lanton/utils/colors.dart';

import '../i18n/strings.g.dart';
import '../providers/me.dart';
import '../utils/routes.dart';
import '../utils/sheets.dart';
import '../widgets/sheets.dart';
import '../widgets/text.dart';
import '../widgets/tiles.dart';
import '../widgets/user.dart';
import '../widgets/wrappers.dart';
import 'kyc.dart';
import '../providers/app_update.dart';

class MePage extends ConsumerWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).value;
    final appUpdateInfo = ref.watch(appUpdateProvider).value;
    final bakongLinkAccountInfo = ref.watch(apiBakongLinkAccountInfoProvider);
    final hasBadge = appUpdateInfo != null && appUpdateInfo.unread;
    return Scaffold(
      appBar: AppBar(title: Text(t.me.self)),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: InkWell(
                onTap: () => context.pushNamed(AppRoute.profileSettings.name),
                child: Row(
                  spacing: 10,
                  children: [
                    OvalAvatar(avatar: me?.avatar, width: 60, height: 60),
                    Expanded(
                      child: Text(
                        me?.nickname ?? '',
                        style: makeTextStyle(
                          fontSize: 20,
                          weight: AppFontWeight.medium,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
                    titleText: context.t.me.security,
                    hasDetail: true,
                    onTap: () {
                      context.pushNamed(AppRoute.securitySettings.name);
                    },
                  ),
                  _divider,
                  AppListTile(
                    leadingImage: 'assets/me_kyc.png',
                    titleText: t.me.kyc,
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
                    titleText: t.me.language,
                    hasDetail: true,
                    onTap: () {
                      context.pushNamed(AppRoute.languageSettings.name);
                    },
                  ),
                  _divider,
                  AppListTile(
                    leadingImage: 'assets/me_contact_us.png',
                    titleText: t.me.contactUs,
                    hasDetail: true,
                    onTap: () {
                      showAppSheet(
                        context,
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
                    title: hasBadge
                        ? RichText(
                            text: TextSpan(
                              text: t.me.settings,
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
                        : Text(t.me.settings),
                    hasDetail: true,
                    onTap: () {
                      ref.read(appUpdateProvider.notifier).read();
                      context.pushNamed(AppRoute.settings.name);
                    },
                  ),
                  AppListTile(
                    leadingImage: 'assets/bakong_settings.png',
                    titleText: t.me.bakongWallet,
                    trailingText: bakongLinkAccountInfo.value?.linkStatus == true ? t.common.alreadyBound : t.common.notBound,
                    trailing: bakongLinkAccountInfo.isLoading ? const CupertinoActivityIndicator() : null,
                    hasDetail: true,
                    onTap: () {
                      if ( bakongLinkAccountInfo.isLoading) return;

                      if (me?.isKYCed != true) { // 必须先进行实名认证
                        context.pushNamed(AppRoute.kycAuth.name);
                        return;
                      }

                      context.pushNamed(bakongLinkAccountInfo.value?.pinStatus == true ? AppRoute.bakongPinVerify.name : AppRoute.bakongPinSet.name);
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
