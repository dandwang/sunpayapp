import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/utils/constants.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n/strings.g.dart';
import '../models/otc.dart';
import '../models/payment.dart';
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
import 'payment_process.dart';
import 'pin_code_verify.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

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
              const _Asset(),
              const _MainButtons(),
              const SizedBox(height: 4),
              const _PayService(),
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
          Image.asset('assets/home_logo.png'),
          IconButton(
            onPressed: () async {
              final code = await showPinCodeVerify(
                context,
                contentView: const OtcPinCodeContentView(
                  symbol: 'KHR',
                  amount: '263',
                  to: 'Dong'
                ),
              );
              print('code $code');
              // await showPaymentProcess(
              //   context: context,
              //   accountId: 'account',
              //   asyncPayment: () async {
              //     try {
              //       // sign order
              //       await Future.delayed(const Duration(seconds: 3));
              //       // payment succeeded
              //       return OtcPaymentResult(
              //         orderId: '12955934036',
              //         status: PaymentStatus.succeed,
              //         symbol: 'USD',
              //         amount: '666',
              //       );
              //     } catch (e) {
              //       showErrorToast(e);
              //       return OtcPaymentResult.failed('order.bakongNo');
              //     }
              //   },
              // );
            },
            icon: Image.asset('assets/notification.png'),
          ),
        ],
      ),
    );
  }
}

class _Asset extends ConsumerWidget {
  const _Asset();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    final assetVisibleProvider = boolValueProvider(BoolValueClan.assetVisible);
    final assetVisible = ref.watch(assetVisibleProvider);
    final assetsInfo = ref.watch(apiGetAssetsInfoProvider).valueOrNull;
    return Container(
      height: 192,
      padding: const EdgeInsets.symmetric(horizontal: 36),
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/asset_background.png'),
          fit: BoxFit.fill,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextButton(
                  onPressed: () {
                    context.goNamed(AppRoute.assetList.name);
                  },
                  child: Row(
                    children: [
                      AppText(
                        t.finance.asset.self,
                        color: _titleColor,
                        size: AppFontSize.small,
                      ),
                      Icon(Icons.keyboard_arrow_right, color: _titleColor),
                    ],
                  ),
                ),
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
  }

  Color get _titleColor => Colors.white.withAlpha(102);
}

class _MainButtons extends ConsumerWidget {
  const _MainButtons();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    final permissions = ref.watch(apiGetPermissionsProvider).valueOrNull;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ColumnButton(
            iconString: 'assets/home_khqr.png',
            labelString: 'KHQR',
            spacing: _spacing,
            onPressed: () async {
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
          ),
          ColumnButton(
            iconString: 'assets/home_transfer.png',
            labelString: context.t.transfer.self,
            spacing: _spacing,
            onPressed: () async {
              context.goNamed(AppRoute.transfer.name);
            },
          ),
          ColumnButton(
            iconString: 'assets/home_exchange.png',
            labelString: t.exchange.self,
            spacing: _spacing,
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
              context.goNamed(AppRoute.exchange.name);
            },
          ),
          ColumnButton(
            iconString: 'assets/home_favorite.png',
            labelString: t.favorite.self,
            spacing: _spacing,
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  double get _spacing => 6.0;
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
