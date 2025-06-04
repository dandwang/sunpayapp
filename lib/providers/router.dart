import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/models/payment.dart';
import 'package:sunpay/models/transfer.dart';
import 'package:sunpay/pages/exchange.dart';
import 'package:sunpay/pages/exchange_confirm.dart';
import 'package:sunpay/pages/forgot_password.dart';
import 'package:sunpay/pages/payment_result.dart';
import 'package:sunpay/pages/recharge.dart';
import 'package:sunpay/pages/set_name.dart';
import 'package:sunpay/pages/set_password.dart';
import 'package:sunpay/pages/transfer2bakong_bank.dart';
import 'package:sunpay/pages/transfer2bakong_wallet.dart';
import 'package:sunpay/pages/transfer2sunpay.dart';
import 'package:sunpay/pages/transfer_confirm.dart';
import 'package:sunpay/pages/transfer_entry.dart';
import 'package:sunpay/pages/verification_code.dart';

import '../common/utils/text.dart';
import '../models/coin.dart';
import '../models/web.dart';
import '../pages/asset_list.dart';
import '../pages/coin_bill_list.dart';
import '../pages/contact_us.dart';
import '../pages/edit_avatar.dart';
import '../pages/edit_nickname.dart';
import '../pages/edit_phone_number.dart';
import '../pages/home.dart';
import '../pages/khqr.dart';
import '../pages/language_settings.dart';
import '../pages/signin.dart';
import '../pages/me.dart';
import '../pages/bill_list.dart';
import '../pages/order_detail.dart';
import '../pages/order_list.dart';
import '../pages/profile_settings.dart';
import '../pages/scan.dart';
import '../pages/scan_to_pay.dart';
import '../pages/security_settings.dart';
import '../pages/settings.dart';
import '../pages/signup.dart';
import '../pages/web.dart';
import '../utils/colors.dart';
import '../utils/globals.dart';
import '../utils/logger.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import 'access_token.dart';

part 'router.g.dart';

@riverpod
GoRouter router(Ref ref) {
  logRef(ref, 'RouterProvider');
  // NOTE: use ref.read here instead of ref.watch
  // because we need the state only on app launching
  final accessToken = ref.read(accessTokenProvider);
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation:
        accessToken == null
            ? '/${AppRoute.login.name}'
            : '/${AppRoute.home.name}',
    routes: [
      _signRoute,
      GoRoute(
        name: AppRoute.web.name,
        path: '/${AppRoute.web.name}',
        builder: (context, state) => WebPage(state.extra as Web),
      ),
      GoRoute(
        name: AppRoute.scan.name,
        path: '/${AppRoute.scan.name}',
        builder: (context, state) => const ScanPage(),
        routes: [
          GoRoute(
            name: AppRoute.scanToPay.name,
            path: '/${AppRoute.scanToPay.name}',
            builder: (context, state) => const ScanToPayPage(),
          ),
        ],
      ),
      GoRoute(
        name: AppRoute.coinBillList.name,
        path: '/${AppRoute.coinBillList.name}',
        builder:
            (context, state) => CoinBillListPage(coin: state.extra as Coin),
      ),
      StatefulShellRoute.indexedStack(
        builder:
            (context, state, navigationShell) => Scaffold(
              body: navigationShell,
              extendBody: true,
              bottomNavigationBar: _BottomAppBar(navigationShell),
              floatingActionButton: IconButton(
                onPressed: () {
                  context.pushNamed(AppRoute.scan.name);
                },
                icon: Image.asset('assets/nav_scan.png'),
              ),
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.centerDocked,
            ),
        branches: _bottomTabBars.map((e) => e.branch).toList(),
      ),
    ],
  );
}

class _BottomAppBar extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const _BottomAppBar(this.navigationShell);

  @override
  State<_BottomAppBar> createState() => _BottomAppBarState();
}

class _BottomAppBarState extends State<_BottomAppBar> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final bars = List.generate(_bottomTabBars.length, (int i) => _bar(i));
    bars.insert(bars.length >> 1, centerPlaceholder());
    return BottomAppBar(
      height: 56,
      color: Colors.white,
      padding: EdgeInsets.zero,
      shape: const CircularNotchedRectangle(),
      child: Row(children: bars),
    );
  }

  Widget centerPlaceholder() =>
      const Expanded(flex: 1, child: SizedBox.expand());

  Widget _bar(int index) {
    final bar = _bottomTabBars[index];
    final selected = index == _selectedIndex;
    return Expanded(
      flex: 2,
      child: ColumnButton(
        icon: selected ? bar.item.activeIcon : bar.item.icon,
        label: makeText(
          bar.item.label!,
          color: selected ? AppColors.primary : AppColors.text2,
          fontSize: 10,
        ),
        padding: EdgeInsets.zero,
        alignment: Alignment.center,
        onPressed: () {
          widget.navigationShell.goBranch(index);
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}

typedef BottomTabBar =
    ({BottomNavigationBarItem item, StatefulShellBranch branch});

List<BottomTabBar> _bottomTabBars = [
  (
    item: BottomNavigationBarItem(
      icon: Image.asset('assets/nav_home.png'),
      activeIcon: Image.asset('assets/nav_home_selected.png'),
      label: '首页',
    ),
    branch: StatefulShellBranch(
      routes: [
        GoRoute(
          name: AppRoute.home.name,
          path: '/${AppRoute.home.name}',
          builder: (context, state) => const HomePage(),
          routes: [
            _khqrRoute,
            _transferRoute,
            _exchangeRoute,
            _rechargeRoute,
            GoRoute(
              path: AppRoute.paymentResult.name,
              name: AppRoute.paymentResult.name,
              parentNavigatorKey: rootNavigatorKey,
              builder:
                  (_, state) =>
                      PaymentResultPage(data: state.extra as PaymentResult),
            ),
            GoRoute(
              path: AppRoute.assetList.name,
              name: AppRoute.assetList.name,
              parentNavigatorKey: rootNavigatorKey,
              builder: (_, state) => const AssetListPage(),
            ),
          ],
        ),
      ],
    ),
  ),
  (
    item: BottomNavigationBarItem(
      icon: Image.asset('assets/nav_card.png'),
      activeIcon: Image.asset('assets/nav_card_selected.png'),
      label: '卡片',
    ),
    branch: StatefulShellBranch(
      routes: [
        GoRoute(
          name: AppRoute.orderList.name,
          path: '/${AppRoute.orderList.name}',
          builder: (context, state) => const OrderListPage(),
          routes: [
            GoRoute(
              parentNavigatorKey: rootNavigatorKey,
              name: AppRoute.orderDetail.name,
              path: '/${AppRoute.orderDetail.name}',
              builder: (context, state) => const OrderDetailPage(),
            ),
          ],
        ),
      ],
    ),
  ),
  (
    item: BottomNavigationBarItem(
      icon: Image.asset('assets/nav_bill.png'),
      activeIcon: Image.asset('assets/nav_bill_selected.png'),
      label: '账单',
    ),
    branch: StatefulShellBranch(
      routes: [
        GoRoute(
          name: AppRoute.billList.name,
          path: '/${AppRoute.billList.name}',
          builder: (context, state) => const BillListPage(),
        ),
      ],
    ),
  ),
  (
    item: BottomNavigationBarItem(
      icon: Image.asset('assets/nav_me.png'),
      activeIcon: Image.asset('assets/nav_me_selected.png'),
      label: '我的',
    ),
    branch: StatefulShellBranch(
      routes: [
        GoRoute(
          name: AppRoute.me.name,
          path: '/${AppRoute.me.name}',
          builder: (context, state) => const MePage(),
          routes: [
            GoRoute(
              parentNavigatorKey: rootNavigatorKey,
              name: AppRoute.profileSettings.name,
              path: '/${AppRoute.profileSettings.name}',
              builder: (context, state) => const ProfileSettingsPage(),
              routes: [
                GoRoute(
                  parentNavigatorKey: rootNavigatorKey,
                  name: AppRoute.editAvatar.name,
                  path: '/${AppRoute.editAvatar.name}',
                  builder: (context, state) => const EditAvatarPage(),
                ),
                GoRoute(
                  parentNavigatorKey: rootNavigatorKey,
                  name: AppRoute.editNickname.name,
                  path: '/${AppRoute.editNickname.name}',
                  builder: (context, state) => const EditNicknamePage(),
                ),
                GoRoute(
                  parentNavigatorKey: rootNavigatorKey,
                  name: AppRoute.editPhoneNumber.name,
                  path: '/${AppRoute.editPhoneNumber.name}',
                  builder: (context, state) => EditPhoneNumberPage(),
                ),
              ],
            ),
            GoRoute(
              parentNavigatorKey: rootNavigatorKey,
              name: AppRoute.securitySettings.name,
              path: '/${AppRoute.securitySettings.name}',
              builder: (context, state) => const SecuritySettingsPage(),
            ),
            GoRoute(
              parentNavigatorKey: rootNavigatorKey,
              name: AppRoute.languageSettings.name,
              path: '/${AppRoute.languageSettings.name}',
              builder: (context, state) => const LanguageSettingsPage(),
            ),
            GoRoute(
              parentNavigatorKey: rootNavigatorKey,
              name: AppRoute.contactUs.name,
              path: '/${AppRoute.contactUs.name}',
              builder: (context, state) => const ContactUsPage(),
            ),
            GoRoute(
              parentNavigatorKey: rootNavigatorKey,
              name: AppRoute.settings.name,
              path: '/${AppRoute.settings.name}',
              builder: (context, state) => const SettingsPage(),
            ),
          ],
        ),
      ],
    ),
  ),
];

GoRoute _signRoute = GoRoute(
  name: AppRoute.login.name,
  path: '/${AppRoute.login.name}',
  builder: (context, state) => const SigninPage(),
  routes: [
    GoRoute(
      name: AppRoute.signup.name,
      path: '/${AppRoute.signup.name}',
      builder: (context, state) => const SignupPage(),
      pageBuilder: (_, __) => const CupertinoPage(child: SignupPage()),
      routes: [
        GoRoute(
          name: AppRoute.setName.name,
          path: '/${AppRoute.setName.name}',
          pageBuilder: (_, state) {
            final data = state.extra as Map;
            return CupertinoPage(
              child: SetNamePage(
                telCode: data['mobileArea'],
                telNo: data['mobileNo'],
                verificationCode: data['verifyCode']!,
              ),
            );
          },
        ),
      ],
    ),
    GoRoute(
      name: AppRoute.forgotPassword.name,
      path: '/${AppRoute.forgotPassword.name}',
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      name: AppRoute.setPassword.name,
      path: '/${AppRoute.setPassword.name}',
      builder:
          (context, state) => SetPasswordPage(options: state.extra as Map?),
    ),

    /// Use [context.pushName] instead of [context.goName]
    GoRoute(
      name: AppRoute.verificationCode.name,
      path: '/${AppRoute.verificationCode.name}',
      pageBuilder: (_, state) {
        final data = state.extra as Map;
        return CupertinoPage(
          child: VerificationCodePage(
            telCode: data['mobileArea'],
            telNo: data['mobileNo'],
            routeChain: data['routeChain'],
          ),
        );
      },
    ),
  ],
);

GoRoute _khqrRoute = GoRoute(
  path: AppRoute.khqr.name,
  name: AppRoute.khqr.name,
  parentNavigatorKey: rootNavigatorKey,
  builder: (context, state) => const KhqrPage(),
);

GoRoute _transferRoute = GoRoute(
  path: AppRoute.transfer.name,
  name: AppRoute.transfer.name,
  parentNavigatorKey: rootNavigatorKey,
  pageBuilder: (_, __) {
    return const CupertinoPage(child: TransferEntryPage());
  },
  routes: [
    GoRoute(
      path: AppRoute.transfer2Sunpay.name,
      name: AppRoute.transfer2Sunpay.name,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, __) {
        return const CupertinoPage(child: Transfer2SunpayPage());
      },
    ),
    GoRoute(
      path: AppRoute.transfer2BakongBank.name,
      name: AppRoute.transfer2BakongBank.name,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, __) {
        return const CupertinoPage(child: Transfer2BakongBankPage());
      },
    ),
    GoRoute(
      path: AppRoute.transfer2BakongWallet.name,
      name: AppRoute.transfer2BakongWallet.name,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, __) {
        return const CupertinoPage(child: Transfer2BakongWalletPage());
      },
    ),
    GoRoute(
      path: AppRoute.transferConfirm.name,
      name: AppRoute.transferConfirm.name,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, state) {
        return CupertinoPage(
          child: TransferConfirmPage(data: state.extra as TransferPreview),
        );
      },
    ),
  ],
);

GoRoute _exchangeRoute = GoRoute(
  path: AppRoute.exchange.name,
  name: AppRoute.exchange.name,
  parentNavigatorKey: rootNavigatorKey,
  pageBuilder: (_, __) {
    return const CupertinoPage(child: ExchangePage());
  },
  routes: [
    GoRoute(
      path: AppRoute.exchangeConfirm.name,
      name: AppRoute.exchangeConfirm.name,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, state) {
        return const CupertinoPage(child: ExchangeConfirmPage());
      },
    ),
  ],
);

GoRoute _rechargeRoute = GoRoute(
  path: AppRoute.recharge.name,
  name: AppRoute.recharge.name,
  parentNavigatorKey: rootNavigatorKey,
  pageBuilder: (_, __) {
    return const CupertinoPage(child: RechargePage());
  },
);
