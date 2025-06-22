import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/utils/constants.dart';
import 'package:url_launcher/url_launcher.dart';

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

class MePage extends ConsumerWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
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
                    OvalAvatar(user: me, width: 60, height: 60),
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
                    leadingImage: '$assetPath/me_security.png',
                    titleText: context.t.me.security,
                    hasDetail: true,
                    onTap: () {
                      context.pushNamed(AppRoute.securitySettings.name);
                    },
                  ),
                  _divider,
                  AppListTile(
                    leadingImage: '$assetPath/me_kyc.png',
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
                    leadingImage: '$assetPath/me_language.png',
                    titleText: t.me.language,
                    hasDetail: true,
                    onTap: () {
                      context.pushNamed(AppRoute.languageSettings.name);
                    },
                  ),
                  _divider,
                  AppListTile(
                    leadingImage: '$assetPath/me_contact_us.png',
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
                    leadingImage: '$assetPath/me_settings.png',
                    titleText: t.me.settings,
                    hasDetail: true,
                    onTap: () {
                      context.pushNamed(AppRoute.settings.name);
                    },
                  ),
                  if (kDebugMode)
                    AppListTile(
                      titleText: 'test launch uri',
                      onTap: () {
                        final uri = Uri(
                          scheme: appUriScheme,
                          path: AppRoutePathParameter.requestPay.name,
                          queryParameters: {
                            AppRouteQueryParameter.orderId.name: 'D19394885222',
                            AppRouteQueryParameter.symbol.name: 'USD',
                            AppRouteQueryParameter.amount.name: '3.38',
                            AppRouteQueryParameter.to.name: 'Dong',
                            AppRouteQueryParameter.callbackRoute.name:
                                'callbackRoute',
                          },
                        );
                        // final uri = Uri(
                        //   scheme: appUriScheme,
                        //   path: AppRoutePathParameter.requestAuthorize.name,
                        //   queryParameters: {
                        //     AppRouteQueryParameter.appCode.name: 'appCode',
                        //     AppRouteQueryParameter.authAppId.name: 'authAppId',
                        //     AppRouteQueryParameter.authState.name: 'authState',
                        //     AppRouteQueryParameter.authSign.name: 'sauthSigns',
                        //     AppRouteQueryParameter.callbackRoute.name:
                        //         'callbackRoute',
                        //   },
                        // );
                        launchUrl(uri);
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
