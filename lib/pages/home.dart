import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/tiles.dart';

import '../providers/me.dart';
import '../widgets/buttons.dart';
import '../widgets/wrappers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      // backgroundColor: Colors.white,
      // appBar: AppBar(
      //   title: Text(t.navigationBar.home),
      //   actions: [
      //     IconButton(
      //       onPressed: () async {
      //         // showToast('验证码错误');
      //         showSheet(context, builder: (p0) => const EditAvatarSheet());
      //         // final coins = [Coin.usd, Coin.khr];
      //         // final selectedCoin = await showSheet<Coin>(
      //         //   context,
      //         //   builder:
      //         //       (_) => SelectCoinSheet(
      //         //         coins: coins,
      //         //         initialSelectedCoin: Coin.usd,
      //         //       ),
      //         // );
      //         // print('selected coin $selectedCoin');
      //       },
      //       icon: const Icon(Icons.music_video),
      //     ),
      //   ],
      // ),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const _TopBar(),
            const _Asset(),
            const _MainButtons(),
            const SizedBox(height: 4),
            const _PayService(),
            const _Banner(),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset('assets/home_logo.png'),
          IconButton(
            onPressed: () {},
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
    final assetVisibleProvider = boolValueProvider(
      BoolValueFamilies.assetVisible,
    );
    final assetVisible = ref.watch(assetVisibleProvider);
    final titleColor = Colors.white.withAlpha(102);
    final usdTextColor = Colors.white.withAlpha(204);
    return Container(
      height: 170,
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
                  Text(
                    'USD账户',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall!.copyWith(color: titleColor),
                  ),
                  Text(
                    '203 393 284',
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: usdTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {
                  // context.goNamed(AppRoute.receiveQrCode.name);
                },
                // style: TextButton.styleFrom(
                //   backgroundColor: Colors.red,
                // ),
                child: Row(
                  children: [
                    Text(
                      '资产',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall!.copyWith(color: titleColor),
                    ),
                    Icon(Icons.keyboard_arrow_right, color: titleColor),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        '余额折合（USD）',
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall!.copyWith(color: titleColor),
                      ),
                      GestureDetector(
                        onTap: () {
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
                  Text(
                    assetVisible ? '\$78,575.00' : '******',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MainButtons extends ConsumerWidget {
  const _MainButtons();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const spacing = 6.0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ColumnButton(
            iconString: 'assets/home_khqr.png',
            labelString: 'KHQR',
            spacing: spacing,
            onPressed: () {},
          ),
          ColumnButton(
            iconString: 'assets/home_transfer.png',
            labelString: 'Transfer',
            spacing: spacing,
            onPressed: () {
              context.goNamed(AppRoute.transfer.name);
            },
          ),
          ColumnButton(
            iconString: 'assets/home_account.png',
            labelString: 'Accounts',
            spacing: spacing,
            onPressed: () {
              context.goNamed(AppRoute.exchange.name);
            },
          ),
          ColumnButton(
            iconString: 'assets/home_favorite.png',
            labelString: 'Favorites',
            spacing: spacing,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

class _PayService extends ConsumerWidget {
  const _PayService();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Pay Services',
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          BoxWrapper(
            // backgroundColor: AppColors.background,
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
              title: const Text('手机'),
              subtitle: const Text('手机充值'),
              trailing: const TileTrailingArrow(),
              onTap: () {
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
    return Container(
      margin: const EdgeInsets.all(16),
      child: AspectRatio(
        aspectRatio: 3 / 1,
        child: FittedBox(
          fit: BoxFit.fill,
          child: Image.asset('assets/asset_background.png'),
        ),
      ),
    );
  }
}
