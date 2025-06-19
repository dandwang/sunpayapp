import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/pages/customer_service.dart';

import '../i18n/strings.g.dart';
import '../models/user.dart';
import '../providers/apis.dart';
import '../providers/me.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/dialogs.dart';
import '../utils/overlays.dart';
import '../utils/permissions.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../widgets/images.dart';
import '../widgets/text.dart';
import '../widgets/tiles.dart';
import '../widgets/wrappers.dart';
import 'kyc.dart';
import 'pin_code_verify.dart';

/// 蓝通
class HomeLtPage extends ConsumerWidget {
  const HomeLtPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(intValueProvider(IntValueClan.refreshHome), (_, __) {
      // refresh assets only when switchign to home page
      ref.invalidate(apiGetAssetsInfoProvider);
    });
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          triggerMode: RefreshIndicatorTriggerMode.anywhere,
          onRefresh: () async {
            ref
              ..invalidate(meProvider)
              ..invalidate(apiGetAssetsInfoProvider)
              ..invalidate(apiGetPermissionsProvider)
              ..invalidate(apiGetAdvertisementProvider);
          },
          child: ListView(
            shrinkWrap: true,
            children: [
              const _Logo(),
              const _AssetWithBakongQrCode(),
              const _MainButtons(),
              const SizedBox(height: 4),
              const _Banner(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Logo extends ConsumerWidget {
  const _Logo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Image.asset('assets/lanton/home_logo.png'),
          // IconButton(
          //   onPressed: () {},
          //   icon: Image.asset('assets/notification.png'),
          // ),
        ],
      ),
    );
  }
}

class _AssetWithBakongQrCode extends ConsumerWidget {
  const _AssetWithBakongQrCode();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    final assetVisibleProvider = boolValueProvider(BoolValueClan.assetVisible);
    final assetVisible = ref.watch(assetVisibleProvider);
    final assetsInfo = ref.watch(apiGetAssetsInfoProvider).valueOrNull;
    final assetView = Container(
      height: 192,
      padding: const EdgeInsets.only(left: 36, right: 19),
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/lanton/asset_background.png'),
          fit: BoxFit.fill,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  AppText(
                    t.user.account,
                    color: _titleColor,
                    size: AppFontSize.small,
                  ),
                  Row(
                    children: [
                      AppText(
                        me?.displayedAccount ?? User.noAccount,
                        color: Colors.white.withAlpha(204),
                        size: AppFontSize.medium,
                        weight: AppFontWeight.semiBold,
                      ),
                      CopyToClipboardButton(me?.account ?? ''),
                    ],
                  ),
                ],
              ),
              CupertinoButton(
                padding: EdgeInsets.zero,
                child: Container(
                  height: 30,
                  padding: const EdgeInsets.only(left: 8, right: 5),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(15),
                    ),
                  ),
                  child: Row(
                    spacing: 5,
                    children: [
                      Image.asset('assets/lanton/asset_overview.png'),
                      AppText(
                        t.finance.asset.self,
                        color: AppColors.grey21,
                        size: AppFontSize.medium,
                      ),
                    ],
                  ),
                ),
                onPressed: () {
                  context.goNamed(AppRoute.assetList.name);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      AppText(
                        t.finance.asset.convertedBalance,
                        color: _titleColor,
                        size: AppFontSize.small,
                      ),
                      InkWell(
                        onTap: () async {
                          if (!assetVisible) {
                            final pinCode = await showPinCodeVerify(context);
                            if (pinCode == null) {
                              return;
                            }
                          }
                          ref.read(assetVisibleProvider.notifier).toggle();
                        },
                        child: SvgPicture.asset(
                          assetVisible
                              ? 'assets/eye_opened.svg'
                              : 'assets/eye_closed.svg',
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppText(
                    assetVisible
                        ? '\$${assetsInfo?.totalBalance ?? "--"}'
                        : '******',
                    color: Colors.white,
                    fontSize: 24,
                    weight: AppFontWeight.semiBold,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    return Stack(
      children: [
        const SizedBox(height: 237,),
        assetView,
        const Positioned(
          left: 0,
          bottom: 15,
          right: 0,
          child: _BakongQrCode(),
        ),
      ],
    );
  }

  Color get _titleColor => Colors.white.withAlpha(102);
}

class _BakongQrCode extends ConsumerWidget {
  const _BakongQrCode();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    final permissions = ref.watch(apiGetPermissionsProvider).valueOrNull;
    final child = Container(
      height: 96,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/lanton/home_bk_bg.png'),
          fit: BoxFit.fill,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(12)
        )
      ),
      child: Column(
        children: [
          const Expanded(child: SizedBox()),
          Expanded(
            child: Row(
              spacing: 5,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/lanton/home_bk_icon.png'),
                const AppText(
                  'KHQR',
                  size: AppFontSize.mediumLarge,
                  weight: AppFontWeight.bold,
                ),
              ],
            )
          ),
        ],
      )
    );
    return CupertinoButton(
      padding: EdgeInsets.zero,
      child: child, 
      onPressed: () {
        final isReady = checkIfUserPermissionReady(me, permissions);
        if (!isReady) return;
        if (!permissions!.bakongIngress) {
          showAppDialog(
            context: context,
            titleText: t.common.tips,
            contentText: t.finance.unavailableFunction,
          );
          return;
        }
        context.goNamed(AppRoute.receiveQrcode.name);
      },
    );
  }
}

class _MainButtons extends ConsumerWidget {
  const _MainButtons();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    final permissions = ref.watch(apiGetPermissionsProvider).valueOrNull;
    final itemWidth = ((MediaQuery.of(context).size.width - 32) / 3) * 0.8;
    final verticalLine = DottedLine(
      direction: Axis.vertical,
      lineLength: itemWidth,
      dashLength: 2,
      dashGapLength: 1,
      dashColor: AppColors.greyD5,
      lineThickness: 0.5,
    );
    final horizontalLine = DottedLine(
      lineLength: itemWidth,
      dashLength: 2,
      dashGapLength: 1,
      dashColor: AppColors.greyD5,
      lineThickness: 0.5,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _GridButton(
                  label: t.transfer.self,
                  assetName: 'home_transfer',
                  onPressed: () {
                    context.pushNamed(AppRoute.transfer.name);
                  },
                ),
              ),
              verticalLine,
              Expanded(
                child: _GridButton(
                  label: t.exchange.self,
                  assetName: 'home_exchange',
                  onPressed: () async {
                    final isReady = checkIfUserPermissionReady(me, permissions);
                    if (!isReady) return;
                    final passed = await checkKycPermission(
                      context,
                      me!,
                      UserOperation.exchange,
                      permissions!,
                    );
                    if (!passed) return;
                    context.pushNamed(AppRoute.exchange.name);
                  },
                ),
              ),
              verticalLine,
              Expanded(
                child: _GridButton(
                  label: '银行卡',
                  assetName: 'home_cards',
                  onPressed: () {
                    context.pushNamed(AppRoute.cards.name);
                  },
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [horizontalLine, horizontalLine, horizontalLine],
          ),
          Row(
            children: [
              Expanded(
                child: _GridButton(
                  label: t.recharge.self,
                  assetName: 'home_recharge',
                  onPressed: () {
                    if (me == null) {
                      showToast(t.error.common.network);
                      return;
                    }
                    if (!me.isKYCed) {
                      showKycAuth(context);
                      return;
                    }
                    context.pushNamed(AppRoute.recharge.name);
                  },
                ),
              ),
              verticalLine,
              Expanded(
                child: _GridButton(
                  label: t.bill.self,
                  assetName: 'home_bills',
                  onPressed: () {
                    context.pushNamed(AppRoute.billList.name);
                  },
                ),
              ),
              verticalLine,
              Expanded(
                child: _GridButton(
                  label: t.customerService.self,
                  assetName: 'home_help',
                  onPressed: () {
                    showCustomerService(context);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GridButton extends StatelessWidget {
  const _GridButton({
    required this.label,
    required this.assetName,
    required this.onPressed,
  });
  final String label;
  final String assetName;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      child: AspectRatio(
        aspectRatio: 1,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Image.asset('assets/lanton/$assetName.png'),
            AppText(label, size: AppFontSize.medium, color: AppColors.grey21,),
          ],
        ),
      ), 
    );
  }
}

class _PayService extends ConsumerWidget {
  const _PayService();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              AppText(
                context.t.home.service,
                size: AppFontSize.mediumLarge,
                weight: AppFontWeight.semiBold,
              ),
            ],
          ),
          const SizedBox(height: 8),
          BoxWrapper(
            backgroundColor: const Color(0xFFF1F1F1),
            borderRadius: 12,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
              leading: Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Image.asset('assets/phone.png'),
              ),
              title: Text(t.phone.self),
              subtitle: Text(t.home.recharge),
              trailing: const TileTrailingArrow(),
              onTap: () async {
                if (me == null) {
                  showToast(t.error.common.network);
                  return;
                }
                if (!me.isKYCed) {
                  showKycAuth(context);
                  return;
                }
                context.goNamed(AppRoute.recharge.name);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Banner extends ConsumerWidget {
  const _Banner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ad = ref.watch(apiGetAdvertisementProvider).valueOrNull;
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background2,
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.hardEdge,
      child: AspectRatio(
        aspectRatio: 3 / 1,
        child: FittedBox(
          fit: BoxFit.fill,
          child: ad != null ? UriImage(ad.imageUrl) : null,
        ),
      ),
    );
  }
}
