import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/app_update.dart';
import '../providers/me.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/dialogs.dart';
import '../utils/routes.dart';
import '../utils/sheets.dart';
import '../widgets/sheets.dart';
import '../widgets/text.dart';
import '../widgets/tiles.dart';
import '../widgets/user.dart';
import '../widgets/wrappers.dart';
import 'kyc.dart';
import 'pin_code_verify.dart';
import '/modules/theme/providers.dart';
import '/widgets/scaffolds.dart';

class MePage extends ConsumerWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).value;
    final appUpdateInfo = ref.watch(appUpdateProvider).value;
    final bakongLinkAccountInfo = ref.watch(apiBakongLinkAccountInfoProvider);
    final hasBadge = appUpdateInfo != null && appUpdateInfo.unread;

    return AppScaffold(
      appBar: ScaffoldAppBar(title: Text(t.me.self)),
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
                    Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        OvalAvatar(avatar: me?.avatar, width: 60, height: 60),
                        _VipLogo()
                      ],
                    ),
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
                  _divider,
                  AppListTile(
                    leadingImage: 'assets/me_themes.png',
                    titleText: t.themes.self,
                    hasDetail: true,
                    onTap: () {
                      context.pushNamed(AppRoute.themes.name);
                    },
                  ),
                  _divider,
                  AppListTile(
                    leadingImage: 'assets/bakong_settings.png',
                    titleText: t.me.bakongWallet,
                    trailingText: bakongLinkAccountInfo.value?.linkStatus == true ? t.common.alreadyBound : t.common.notBound,
                    trailing: bakongLinkAccountInfo.isLoading ? const CupertinoActivityIndicator() : null,
                    hasDetail: true,
                    onTap: () {
                      if (bakongLinkAccountInfo.isLoading) return;

                      if (me?.isKYCed != true) { // 必须先进行实名认证
                        context.pushNamed(AppRoute.kycAuth.name);
                        return;
                      }

                      if (bakongLinkAccountInfo.value?.pinStatus == true) {

                        showAppSheet(
                          context,
                          clipBehavior: .antiAlias,
                          isDismissible: false,
                          hasPadding: true,
                          builder: (ctx) => Consumer(
                            builder: (context, innerRef, child) {
                              final pinShowProvider = boolValueProvider(.bakongPinShow);
                              final pinLoadingProvider = boolValueProvider(.bakongPinShowLoading);
                              final pinProvider = stringValueProvider(.bakongPin);
                              final pinValue = innerRef.watch(stringValueProvider(.bakongPin));
                              final pinVisible = innerRef.watch(pinShowProvider);
                              final pinLoading = innerRef.watch(pinLoadingProvider);

                              return Column(
                                spacing: 20,
                                mainAxisSize: .min,
                                children: [
                                  AppBar(
                                    automaticallyImplyLeading: false,
                                    backgroundColor: Colors.white,
                                    title: Text(t.bakongPinReset.title),
                                    actions: const [CloseButton()],
                                  ),
                                  Padding(
                                    padding: const .symmetric(vertical: 20),
                                    child: Row(
                                      spacing: 5,
                                      children: List.generate(
                                        7,
                                        (index) => Expanded(
                                          child: index == 6 ? GestureDetector(
                                            onTap: () async {
                                              debugPrint('pinLoading: $pinLoading, pinVisible: $pinVisible');
                                              if (pinLoading) return;

                                              if (!pinVisible) {
                                                try {
                                                  ref.read(pinLoadingProvider.notifier).set(true);

                                                  final pinCode = await ref.read(
                                                    apiBakongLinkAccountShowPinProvider(
                                                      payPassword: await showPinCodeVerify(ref)
                                                    ).future
                                                  );
                                                  ref.read(pinProvider.notifier).set(pinCode);
                                                } finally {
                                                  ref.read(pinLoadingProvider.notifier).set(false);
                                                }
                                              }

                                              ref.read(pinShowProvider.notifier).toggle();
                                            },
                                            child: pinLoading ? const CupertinoActivityIndicator() : SvgPicture.asset(pinVisible ? 'assets/eye_opened.svg' : 'assets/eye_closed.svg'),
                                          ) : AspectRatio(
                                            aspectRatio: 1,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: AppColors.greyF8,
                                                borderRadius: .circular(6),
                                              ),
                                              child: Center(child: Text(pinVisible ? pinValue[index] : '*', style: const .new(fontSize: 22))),
                                            ),
                                          )
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const .symmetric(horizontal: 11, vertical: 18),
                                    decoration: BoxDecoration(
                                      color: AppColors.orange98.withAlpha(23),
                                      borderRadius: .circular(4),
                                    ),
                                    child: Text(t.bakongPinReset.tips, style: const .new(color: AppColors.orange28))
                                  ),
                                  OutlinedButton(
                                    onPressed: () async {
                                      ctx.pop();
                                      final isOk = await showAppDialog(
                                        context: context,
                                        titleText: t.bakongPinCancel.title,
                                        contentText: t.bakongPinCancel.subtitle,
                                      ).then((isOk) => isOk ?? false);

                                      if (isOk && ref.context.mounted) {
                                        await ref.read(apiBakongLinkAccountRevokePinProvider.future);
                                        ref.invalidate(apiBakongLinkAccountInfoProvider);
                                      }
                                    },
                                    style: OutlinedButton.styleFrom(
                                      padding: const .symmetric(horizontal: 60, vertical: 8),
                                      shape:const RoundedRectangleBorder(
                                      borderRadius: .all(.circular(6)),
                                    )),
                                    child: Text(t.bakongPinReset.resetButton),
                                  ),
                                  SizedBox(height: max(MediaQuery.of(context).padding.bottom, 24)),
                                ],
                              );
                            }
                          ),
                        );
                        return;
                      }

                      context.pushNamed(AppRoute.bakongPinSet.name);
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

class _VipLogo extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider);
    if (me.value == null || me.value!.vipLevel <= 0) {
      return const SizedBox();
    }
    final primaryColor = ref.watch(appThemeProvider).colorScheme.primary;
    return Container(
      height: 20,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          colors: [
            Color.lerp(primaryColor, Colors.white, .5)!,
            Color.lerp(primaryColor, Colors.white, .1)!,
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        spacing: 3,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset('assets/diamond_white.svg'),
          Text(
            'Lv ${me.value?.vipLevel}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: .bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}