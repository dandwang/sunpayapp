import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../common/extensions/string.dart';
import '../i18n/strings.g.dart';
import '../models/assets.dart';
import '../models/exchange.dart';
import '../models/order.dart';
import '../models/payee.dart';
import '../models/payment.dart';
import '../models/thunes/client.dart';
import '../models/transfer.dart';
import '../models/web.dart';
import '../modules/internal_message/models.dart';
import '../modules/internal_message/pages/note_detail.dart';
import '../modules/internal_message/pages/notes.dart';
import '../modules/internal_message/providers.dart';
import '../pages/asset_list.dart';
import '../pages/authorization.dart';
import '../pages/bakong_pin_confirm.dart';
import '../pages/bakong_pin_set.dart';
import '../pages/bakong_pin_verify.dart';
import '../pages/batch_transfer.dart';
import '../pages/bill_list.dart';
import '../pages/cards.dart';
import '../pages/change_avatar.dart';
import '../pages/change_nickname.dart';
import '../pages/change_password.dart';
import '../pages/coined_bill_list.dart';
import '../pages/col_elec_bill.dart';
import '../pages/col_entry.dart';
import '../pages/col_phone_bill.dart';
import '../pages/col_water_bill.dart';
import '../pages/contact_us.dart';
import '../pages/customer_service.dart';
import '../pages/embedded_web.dart';
import '../pages/embedded_web_payment.dart';
import '../pages/embedded_web_waiting_payment.dart';
import '../pages/exchange.dart';
import '../pages/exchange_confirm.dart';
import '../pages/export_bills.dart';
import '../pages/export_bills_history.dart';
import '../pages/forgot_password.dart';
import '../pages/home.dart';
import '../pages/kyc.dart';
import '../pages/language_settings.dart';
import '../pages/life.dart';
import '../pages/me.dart';
import '../pages/pattern_lock.dart';
import '../pages/payment.dart';
import '../pages/payment_process.dart';
import '../pages/payment_result.dart';
import '../pages/phone_number.dart';
import '../pages/pin_code_verify.dart';
import '../pages/profile_settings.dart';
import '../pages/receive_qrcode.dart';
import '../pages/scan.dart';
import '../pages/scan_to_pay.dart';
import '../pages/security_settings.dart';
import '../pages/set_name.dart';
import '../pages/set_password.dart';
import '../pages/set_pin_code.dart';
import '../pages/settings.dart';
import '../pages/signin.dart';
import '../pages/signup.dart';
import '../pages/thunes_contact_list.dart';
import '../pages/thunes_entry.dart';
import '../pages/thunes_input_amount.dart';
import '../pages/thunes_order_list.dart';
import '../pages/thunes_payment.dart';
import '../pages/transfer2bakong_bank.dart';
import '../pages/transfer2bakong_wallet.dart';
import '../pages/transfer2lantonpay.dart';
import '../pages/transfer_confirm.dart';
import '../pages/transfer_entry.dart';
import '../pages/verification_code.dart';
import '../pages/verify_password.dart';
import '../pages/verify_phone_number.dart';
import '../pages/web.dart';
import '../pages/web_login_auth.dart';
import '../pages/themes.dart';
import '../providers/app_update.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/dialogs.dart';
import '../utils/globals.dart';
import '../utils/logger.dart';
import '../utils/permissions.dart';
import '../utils/routes.dart';
import 'access_token.dart';
import 'apis.dart';
import 'me.dart';
import '/models/customer_service.dart';
import '../pages/splash_screen.dart';

part 'router.g.dart';

// lanton-uat KHQR: TEL: +855 1234567, 3000 KHR
// const _qrcode = '00020101021229440013testkhqr@lant01099691000720210Lanton Pay520459995303116540430005802KH5911855-12345676010PHNOM PENH62290302PX071919533786964802887699917001317603423809746304B01F';
// lanton-uat KHQR: TEL: +855 1234567, 0 USD
// const _qrcode = '00020101021129440013testkhqr@lant01099691000720210Lanton Pay5204599953038405802KH5911855-12345676010PHNOM PENH62290302PX071919533786964802887699917001317604100744706304E7E0';
const _qrcode = '';

const _shellRouteName = 'shell';
final _shellNavigatorKey = GlobalKey<StatefulNavigationShellState>();

Uri? _lastUri;
Uri? pendingDeepLink;

@riverpod
GoRouter router(Ref ref) {
  logRef(ref, 'RouterProvider');
  // NOTE: use ref.read here instead of ref.watch
  // because we need the state only on app launching
  String initialLocation;
  if (Platform.isAndroid) {
    initialLocation = AppRoute.splashScreen.path;
  } else {
    final accessToken = ref.read(accessTokenProvider);
    initialLocation = accessToken == null
        ? AppRoute.login.path
        : AppRoute.home.path;
  }
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    observers: [_RouteObserver(ref)],
    routes: [
      GoRoute(
        path: AppRoute.splashScreen.path,
        name: AppRoute.splashScreen.name,
        builder: (context, state) => const SplashScreenPage(),
      ),
      _signRoute,
      GoRoute(
        name: AppRoute.pinCodeVerify.name,
        path: AppRoute.pinCodeVerify.path,
        builder: (context, state) {
          final parameters = state.uri.queryParameters;
          final countryCode =
              parameters[AppRouteQueryParameter.countryCode.name]!;
          final phoneNumber =
              parameters[AppRouteQueryParameter.phoneNumber.name]!;
          final forUpdate =
              parameters[AppRouteQueryParameter.forUpdate.name]?.toBool ??
              false;
          return PinCodeVerifyPage(
            contentView: state.extra as Widget,
            telCode: countryCode,
            telNo: phoneNumber,
            forUpdate: forUpdate,
          );
        },
      ),
      GoRoute(
        name: AppRoute.customerService.name,
        path: AppRoute.customerService.path,
        builder: (context, state) {
          final type = state.extra as CustomerServiceType;
          return CustomerServicePage(type: type);
        },
      ),
      GoRoute(
        name: AppRoute.setName.name,
        path: AppRoute.setName.path,
        builder: (context, state) {
          final parameters = state.uri.queryParameters;
          final token = parameters[AppRouteQueryParameter.token.name]!;
          return SetNamePage(token: token);
        },
      ),
      GoRoute(
        name: AppRoute.setPassword2.name,
        path: AppRoute.setPassword2.path,
        builder: (context, state) {
          return SetPassword2Page(options: state.extra as Map);
        },
      ),
      GoRoute(
        name: AppRoute.setPinCode.name,
        path: AppRoute.setPinCode.path,
        builder: (context, state) {
          final parameters = state.uri.queryParameters;
          final token = parameters[AppRouteQueryParameter.token.name];
          final oldPinCode = parameters[AppRouteQueryParameter.password.name];
          final verificationCode =
              parameters[AppRouteQueryParameter.verificationCode.name];
          return SetPinCodePage(
            token: token,
            oldPinCode: oldPinCode,
            verificationCode: verificationCode,
          );
        },
      ),
      GoRoute(
        name: AppRoute.verificationCode.name,
        path: AppRoute.verificationCode.path,
        builder: (context, state) {
          final parameters = state.uri.queryParameters;
          final title = parameters[AppRouteQueryParameter.title.name]!;
          final countryCode =
              parameters[AppRouteQueryParameter.countryCode.name]!;
          final phoneNumber =
              parameters[AppRouteQueryParameter.phoneNumber.name]!;
          return VerificationCodePage(
            title: title,
            telCode: countryCode,
            telNo: phoneNumber,
            syncCallAfterVerified:
                state.extra as Future<bool> Function(String)?,
          );
        },
      ),
      GoRoute(
        name: AppRoute.web.name,
        path: AppRoute.web.path,
        builder: (context, state) => WebPage(state.extra as WebInfo),
      ),
      GoRoute(
        name: AppRoute.exportBills.name,
        path: '/${AppRoute.exportBills.name}',
        builder: (context, state) => const ExportBillsPage(),
      ),
      GoRoute(
        name: AppRoute.exportBillsHistory.name,
        path: '/${AppRoute.exportBillsHistory.name}',
        builder: (context, state) => const ExportBillsHistoryPage(),
      ),
      GoRoute(
        name: AppRoute.coinedBillList.name,
        path: AppRoute.coinedBillList.path,
        builder: (context, state) =>
            CoinedBillListPage(asset: state.extra as BillAsset),
      ),
      StatefulShellRoute.indexedStack(
        key: _shellNavigatorKey,
        pageBuilder: (context, state, navigationShell) => MaterialPage(
          name: _shellRouteName,
          child: Scaffold(
            body: navigationShell,
            extendBody: true,
            bottomNavigationBar: _BottomAppBar(navigationShell),
          ),
        ),
        branches: _branches,
      ),
    ],
    redirect: (context, state) {
      logger.i('LantonApp will redirect to: ${state.uri}');
      Uri? redirectedUri = state.uri.scheme == appUriScheme
          ? _redirectForDeepLink(ref, state.uri)
          : state.uri;
      logger.i('LantonApp did redirect to: $redirectedUri');
      _lastUri = redirectedUri;
      return redirectedUri?.toString();
    },
  );
}

// redirected uri path must start with '/'
Uri? _redirectForDeepLink(Ref ref, Uri deepLink) {
  final accessToken = ref.read(accessTokenProvider);
  if (accessToken == null) {
    // user is not logged in, redirect to login page with reason
    return Uri(
      path: AppRoute.login.path,
      queryParameters: {
        AppRouteQueryParameter.reason.name: t.user.requestAfterLogin,
      },
    );
  }
  final fallbackUri = _lastUri ?? Uri(path: AppRoute.home.path);
  final me = ref.read(meProvider).value;
  logger.i('LantonApp redirectForDeepLink me: $me');
  if (me == null || !me.isRegisteredUser) {
    // user is not logged in, save deep link for me
    pendingDeepLink ??= deepLink;
    return fallbackUri;
  }
  if (deepLink.path == AppRoutePathParameter.requestAuthorize.name) {
    return Uri(
      path: '${AppRoute.home.path}${AppRoute.authorization.path}',
      queryParameters: deepLink.queryParameters,
    );
  } else if (deepLink.path == AppRoutePathParameter.requestPay.name) {
    if (!me.isKYCed) {
      return Uri(path: '${AppRoute.home.path}${AppRoute.kyc.path}');
    }
    return Uri(
      path: '${AppRoute.home.path}${AppRoute.payment.path}',
      queryParameters: deepLink.queryParameters,
    );
  }
  // don't return null for deeplink or got no route error
  return fallbackUri;
}

class _BottomAppBar extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;
  const _BottomAppBar(this.navigationShell);

  void onTap(WidgetRef ref, int index) {
    final me = ref.read(meProvider).value;
    final permissions = ref.read(apiGetPermissionsProvider).value;
    switch (index) {
      case 0: // switch to home page
        if (navigationShell.currentIndex == 0) return;
        ref
          ..invalidate(apiGetAssetsInfoProvider)
          ..invalidate(unreadNoteListProvider);
        navigationShell.goBranch(0);
      case 1:
        if (kDebugMode && _qrcode.isNotEmpty) {
          handleQrcode(ref.context, ref, _qrcode);
        } else {
          final isReady = checkIfUserPermissionReady(me, permissions);
          if (!isReady) return;
          if (!me!.isKYCed) {
            showGoKycDialog(ref.context);
            return;
          }
          if (!permissions!.bakongEgress) {
            showAppDialog(
              context: ref.context,
              titleText: t.common.tips,
              contentText: t.finance.unavailableFunction,
            );
            return;
          }
          ref.context.goNamed(AppRoute.scan.name);
        }
      case 2: // switch to me page
        if (navigationShell.currentIndex == 1) return;
        ref.read(meProvider.notifier).reload();
        ref.invalidate(apiBakongLinkAccountInfoProvider);
        navigationShell.goBranch(1);
      default:
    }
  }

  Future<void> handleQrcode(
    BuildContext context,
    WidgetRef ref,
    String qrcode,
  ) async {
    final payee = await ref.read(apiParseQrcodeProvider(qrcode: qrcode).future);
    if (!context.mounted) return;
    context.pushReplacementNamed(
      AppRoute.scanToPay.name,
      extra: (qrcode, payee),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<BottomNavigationBarItem> barItems = [
      BottomNavigationBarItem(
        icon: Image.asset('assets/nav_home.png'),
        activeIcon: Image.asset('assets/nav_home_selected.png'),
        // label: context.t.home.self,
      ),
      BottomNavigationBarItem(icon: Image.asset('assets/nav_scan.png')),
      BottomNavigationBarItem(
        icon: Image.asset('assets/nav_me.png'),
        activeIcon: Image.asset('assets/nav_me_selected.png'),
        // label: context.t.me.self,
      ),
    ];

    final appUpdateInfo = ref.watch(appUpdateProvider).value;
    final hasBadge = appUpdateInfo != null && appUpdateInfo.unread;

    /// 首页
    final homeButton = InkWell(
      onTap: () => onTap(ref, 0),
      child: navigationShell.currentIndex == 0
          ? barItems[0].activeIcon
          : barItems[0].icon,
    );

    /// 扫码
    final scanButton = InkWell(
      onTap: () => onTap(ref, 1),
      child: barItems[1].icon,
    );

    /// 个人中心
    Widget meButton = navigationShell.currentIndex == 1
        ? barItems[2].activeIcon
        : barItems[2].icon;
    if (hasBadge) {
      meButton = Center(
        child: Badge(backgroundColor: AppColors.red, child: meButton),
      );
    }
    meButton = InkWell(child: meButton, onTap: () => onTap(ref, 2));

    final child = BottomAppBar(
      height: Platform.isAndroid ? 64 : 56,
      color: Colors.white,
      padding: EdgeInsets.zero,
      // elevation: 10,
      // shadowColor: Colors.black12,
      // shape: const CircularNotchedRectangle(),
      child: Row(
        children: [
          Expanded(child: homeButton),
          Expanded(child: scanButton),
          Expanded(child: meButton),
        ],
      ),
    );
    return Container(
      decoration: BoxDecoration(boxShadow: kElevationToShadow[1]),
      child: child,
    );
  }
}

List<StatefulShellBranch> _branches = [
  StatefulShellBranch(
    routes: [
      GoRoute(
        name: AppRoute.home.name,
        path: AppRoute.home.path,
        builder: (context, state) => const HomePage(),
        routes: [
          GoRoute(
            name: AppRoute.thunesEntry.name,
            path: AppRoute.thunesEntry.path,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const ThunesEntryPage(),
            routes: [
              GoRoute(
                name: AppRoute.thunesInputAmount.name,
                path: AppRoute.thunesInputAmount.path,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const ThunesInputAmountPage(),
                routes: [
                  GoRoute(
                    name: AppRoute.thunesPayment.name,
                    path: AppRoute.thunesPayment.path,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => ThunesPaymentPage(
                      order: state.extra as ThunesResponsedOrder,
                    ),
                  ),
                ],
              ),
              GoRoute(
                name: AppRoute.thunesContactList.name,
                path: AppRoute.thunesContactList.path,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final parameters = state.uri.queryParameters;
                  final withdrawWayId =
                      parameters[AppRouteQueryParameter.id.name];
                  return ThunesContactListPage(withdrawWayId: withdrawWayId);
                },
              ),
              GoRoute(
                name: AppRoute.thunesOrderList.name,
                path: AppRoute.thunesOrderList.path,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const ThunesOrderListPage(),
              ),
            ],
          ),
          GoRoute(
            name: AppRoute.kyc.name,
            path: AppRoute.kyc.path,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) {
              final parameters = state.uri.queryParameters;
              final shouldPopup =
                  parameters[AppRouteQueryParameter.shouldDo.name];
              return KycPage(
                shouldPopup: shouldPopup != null
                    ? bool.tryParse(shouldPopup)
                    : false,
              );
            },
            routes: [
              GoRoute(
                name: AppRoute.kycAuth.name,
                path: AppRoute.kycAuth.path,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const KycAuthPage(),
              ),
              GoRoute(
                name: AppRoute.kycCardImages.name,
                path: AppRoute.kycCardImages.path,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const KycCardImagesPage(),
              ),
            ],
          ),
          GoRoute(
            path: AppRoute.authorization.path,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) {
              final parameters = state.uri.queryParameters;
              final appCode = parameters[AppRouteQueryParameter.appCode.name]!;
              final authAppId =
                  parameters[AppRouteQueryParameter.authAppId.name]!;
              final authState =
                  parameters[AppRouteQueryParameter.authState.name]!;
              final authSign =
                  parameters[AppRouteQueryParameter.authSign.name]!;
              final callerAppScheme =
                  parameters[AppRouteQueryParameter.scheme.name];
              return AuthorizationPage(
                appCode: appCode,
                authAppId: authAppId,
                authState: authState,
                authSign: authSign,
                callerAppScheme: callerAppScheme,
              );
            },
          ),
          GoRoute(
            name: AppRoute.payment.name,
            path: AppRoute.payment.path,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) {
              final parameters = state.uri.queryParameters;
              final orderId = parameters[AppRouteQueryParameter.orderId.name]!;
              final symbol = parameters[AppRouteQueryParameter.symbol.name]!;
              final amount = parameters[AppRouteQueryParameter.amount.name]!;
              final to = parameters[AppRouteQueryParameter.to.name]!;
              final callbackLaunchUrl =
                  parameters[AppRouteQueryParameter.appReturnUrl.name];
              final callerAppScheme =
                  parameters[AppRouteQueryParameter.scheme.name];
              return PaymentPage(
                orderId: orderId,
                symbol: symbol,
                amount: amount,
                to: to,
                callbackLaunchUrl: callbackLaunchUrl,
                callerAppScheme: callerAppScheme,
              );
            },
          ),
          _receiveQrcodeRoute,
          _transferRoute,
          _exchangeRoute,
          _costOfLivingRoute,
          GoRoute(
            name: AppRoute.paymentResult.name,
            path: AppRoute.paymentResult.path,
            parentNavigatorKey: rootNavigatorKey,
            builder: (_, state) =>
                PaymentResultPage(data: state.extra as PaymentResult),
          ),
          GoRoute(
            name: AppRoute.paymentInProgress.name,
            path: AppRoute.paymentInProgress.path,
            parentNavigatorKey: rootNavigatorKey,
            builder: (_, state) {
              final parameters = state.uri.queryParameters;
              final accountId =
                  parameters[AppRouteQueryParameter.account.name]!;
              return PaymentInProcessPage(
                asyncPayment: state.extra as Future<PaymentResult> Function(),
                accountId: accountId,
              );
            },
          ),
          GoRoute(
            name: AppRoute.assetList.name,
            path: AppRoute.assetList.path,
            parentNavigatorKey: rootNavigatorKey,
            builder: (_, state) => const AssetListPage(),
          ),
          GoRoute(
            name: AppRoute.scan.name,
            path: AppRoute.scan.path,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const ScanPage(),
          ),
          GoRoute(
            name: AppRoute.scanToPay.name,
            path: AppRoute.scanToPay.path,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) {
              final (qrcode, payee) = state.extra as (String, Payee);
              return ScanToPayPage(qrcode: qrcode, payee: payee);
            },
          ),
          GoRoute(
            name: AppRoute.cards.name,
            path: AppRoute.cards.path,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const CardsPage(),
          ),
          GoRoute(
            name: AppRoute.billList.name,
            path: AppRoute.billList.path,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const BillListPage(),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.webLoginAuth.name,
            path: AppRoute.webLoginAuth.path,
            pageBuilder: (context, state) {
              final code = state.extra as String;
              return CupertinoPage(child: WebLoginAuth(code: code));
            },
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.batchTransfer.name,
            path: AppRoute.batchTransfer.path,
            pageBuilder: (context, state) {
              final orderId = (state.extra as Map)['id']!;
              return CupertinoPage(child: BatchTransferPage(orderId: orderId));
            },
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.embeddedWeb.name,
            path: AppRoute.embeddedWeb.path,
            pageBuilder: (context, state) => CupertinoPage(
              child: EmbeddedWebPage(
                url:
                    state.uri.queryParameters[AppRouteQueryParameter.url.name]!,
                bridgeName:
                    state.uri.queryParameters[AppRouteQueryParameter.name.name],
              ),
            ),
            routes: [
              GoRoute(
                name: AppRoute.embeddedWebWaitingPayment.name,
                path: AppRoute.embeddedWebWaitingPayment.path,
                parentNavigatorKey: rootNavigatorKey,
                pageBuilder: (context, state) {
                  final order = state.extra as ExternalOrder;
                  return CupertinoPage(
                    child: EmbeddedWebWaitingPaymentPage(order: order),
                  );
                },
              ),
              GoRoute(
                name: AppRoute.embeddedWebPayment.name,
                path: AppRoute.embeddedWebPayment.path,
                parentNavigatorKey: rootNavigatorKey,
                pageBuilder: (context, state) {
                  final ExternalOrder order = (state.extra as Map)['order'];
                  final password = (state.extra as Map)['password'];
                  return CupertinoPage(
                    child: EmbeddedWebPaymentPage(
                      order: order,
                      password: password,
                    ),
                  );
                },
              ),
            ],
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.notes.name,
            path: AppRoute.notes.path,
            builder: (context, state) => const NotesPage(),
            routes: [
              GoRoute(
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoute.noteDetail.name,
                path: AppRoute.noteDetail.path,
                builder: (context, state) =>
                    NoteDetailPage(state.extra as Note),
              ),
            ],
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.life.name,
            path: AppRoute.life.path,
            builder: (context, state) => const LifePage(),
          ),
        ],
      ),
    ],
  ),
  StatefulShellBranch(
    routes: [
      GoRoute(
        name: AppRoute.me.name,
        path: AppRoute.me.path,
        builder: (context, state) => const MePage(),
        routes: [
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.profileSettings.name,
            path: AppRoute.profileSettings.path,
            builder: (context, state) => const ProfileSettingsPage(),
            routes: [
              GoRoute(
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoute.changeAvatar.name,
                path: AppRoute.changeAvatar.path,
                builder: (context, state) => const ChangeAvatarPage(),
              ),
              GoRoute(
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoute.changeNickname.name,
                path: AppRoute.changeNickname.path,
                builder: (context, state) => const ChangeNicknamePage(),
              ),
              GoRoute(
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoute.phoneNumber.name,
                path: AppRoute.phoneNumber.path,
                builder: (context, state) => PhoneNumberPage(),
                routes: [
                  GoRoute(
                    parentNavigatorKey: rootNavigatorKey,
                    name: AppRoute.verifyPhoneNumber.name,
                    path: AppRoute.verifyPhoneNumber.path,
                    builder: (context, state) => VerifyPhoneNumberPage(
                      reason: state.extra as VerifyPhoneNumberReason,
                      oldPinCode:
                          state.uri.queryParameters[AppRouteQueryParameter
                              .password
                              .name],
                    ),
                  ),
                ],
              ),
              GoRoute(
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoute.verifyPassword.name,
                path: AppRoute.verifyPassword.path,
                builder: (context, state) => VerifyPasswordPage(
                  reason: state.extra as VerifyPasswordReason,
                ),
              ),
              GoRoute(
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoute.setPassword.name,
                path: AppRoute.setPassword.path,
                builder: (context, state) => SetPasswordPage(),
              ),
            ],
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.securitySettings.name,
            path: AppRoute.securitySettings.path,
            builder: (context, state) => const SecuritySettingsPage(),
            routes: [
              GoRoute(
                parentNavigatorKey: rootNavigatorKey,
                name: AppRoute.setPatternLock.name,
                path: AppRoute.setPatternLock.path,
                builder: (context, state) => const SetPatternLockPage(),
              ),
            ],
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.languageSettings.name,
            path: AppRoute.languageSettings.path,
            builder: (context, state) => const LanguageSettingsPage(),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.contactUs.name,
            path: AppRoute.contactUs.path,
            builder: (context, state) => const ContactUsPage(),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.settings.name,
            path: AppRoute.settings.path,
            builder: (context, state) => const SettingsPage(),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.bakongPinSet.name,
            path: AppRoute.bakongPinSet.path,
            builder: (context, state) => const BakongPinSetPage(type: .set),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.bakongPinModify.name,
            path: AppRoute.bakongPinModify.path,
            builder: (context, state) => const BakongPinSetPage(type: .modify),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.bakongPinConfirm.name,
            path: AppRoute.bakongPinConfirm.path,
            builder: (context, state) => const BakongPinConfirmPage(type: .set),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.bakongPinModifyConfirm.name,
            path: AppRoute.bakongPinModifyConfirm.path,
            builder: (context, state) =>
                const BakongPinConfirmPage(type: .modify),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.bakongPinVerify.name,
            path: AppRoute.bakongPinVerify.path,
            builder: (context, state) => const BakongPinVerifyPage(),
          ),
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            name: AppRoute.themes.name,
            path: AppRoute.themes.path,
            builder: (context, state) => const ThemesPage(),
          ),
        ],
      ),
    ],
  ),
];

GoRoute _signRoute = GoRoute(
  name: AppRoute.login.name,
  path: AppRoute.login.path,
  builder: (context, state) {
    final reason =
        state.uri.queryParameters[AppRouteQueryParameter.reason.name];
    return SigninPage(reason: reason);
  },
  routes: [
    GoRoute(
      name: AppRoute.signup.name,
      path: AppRoute.signup.path,
      builder: (context, state) => const SignupPage(),
      pageBuilder: (_, _) => const CupertinoPage(child: SignupPage()),
    ),
    GoRoute(
      name: AppRoute.forgotPassword.name,
      path: AppRoute.forgotPassword.path,
      builder: (context, state) => const ForgotPasswordPage(),
    ),
  ],
);

GoRoute _receiveQrcodeRoute = GoRoute(
  name: AppRoute.receiveQrcode.name,
  path: AppRoute.receiveQrcode.path,
  parentNavigatorKey: rootNavigatorKey,
  builder: (context, state) => const ReceiveQrcodePage(),
);

GoRoute _transferRoute = GoRoute(
  name: AppRoute.transfer.name,
  path: AppRoute.transfer.path,
  parentNavigatorKey: rootNavigatorKey,
  pageBuilder: (_, _) {
    return const CupertinoPage(child: TransferEntryPage());
  },
  routes: [
    GoRoute(
      name: AppRoute.transfer2Lantonpay.name,
      path: AppRoute.transfer2Lantonpay.path,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, state) {
        final extra = state.extra as Lanton2LantonPayee?;
        var amount = extra?.amount;
        if (amount == '0') {
          amount = null;
        }
        return CupertinoPage(
          child: Transfer2LantonPayPage(
            account: extra?.userId,
            amount: amount,
            coin: extra?.symbol,
          ),
        );
      },
    ),
    GoRoute(
      name: AppRoute.transfer2BakongBank.name,
      path: AppRoute.transfer2BakongBank.path,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, _) {
        return const CupertinoPage(child: Transfer2BakongBankPage());
      },
    ),
    GoRoute(
      name: AppRoute.transfer2BakongWallet.name,
      path: AppRoute.transfer2BakongWallet.path,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, _) {
        return const CupertinoPage(child: Transfer2BakongWalletPage());
      },
    ),
    GoRoute(
      name: AppRoute.transferConfirm.name,
      path: AppRoute.transferConfirm.path,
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
  name: AppRoute.exchange.name,
  path: AppRoute.exchange.path,
  parentNavigatorKey: rootNavigatorKey,
  pageBuilder: (_, _) {
    return const CupertinoPage(child: ExchangePage());
  },
  routes: [
    GoRoute(
      name: AppRoute.exchangeConfirm.name,
      path: AppRoute.exchangeConfirm.path,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, state) {
        return CupertinoPage(
          child: ExchangeConfirmPage(data: state.extra as ExchangePreview),
        );
      },
    ),
  ],
);

GoRoute _costOfLivingRoute = GoRoute(
  name: AppRoute.costOfLiving.name,
  path: AppRoute.costOfLiving.path,
  parentNavigatorKey: rootNavigatorKey,
  pageBuilder: (_, _) {
    return const CupertinoPage(child: CostOfLivingPage());
  },
  routes: [
    GoRoute(
      name: AppRoute.phoneBill.name,
      path: AppRoute.phoneBill.path,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, _) {
        return const CupertinoPage(child: PhoneBillPage());
      },
    ),
    GoRoute(
      name: AppRoute.waterBill.name,
      path: AppRoute.waterBill.path,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, _) {
        return const CupertinoPage(child: WaterBillPage());
      },
    ),
    GoRoute(
      name: AppRoute.elecBill.name,
      path: AppRoute.elecBill.path,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (_, _) {
        return const CupertinoPage(child: ElecBillPage());
      },
    ),
  ],
);

class _RouteObserver extends NavigatorObserver {
  final Ref ref;

  _RouteObserver(this.ref);

  // @override
  // void didPop(Route route, Route? previousRoute) {
  //   super.didPop(route, previousRoute);
  // }

  @override
  void didPush(Route route, Route? previousRoute) {
    debugPrint('当前路由-name: ${route.settings.name}');
    super.didPush(route, previousRoute);
  }

  // @override
  // void didRemove(Route route, Route? previousRoute) {
  //   super.didRemove(route, previousRoute);
  // }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    debugPrint('当前路由-name: ${newRoute?.settings.name}');
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }

  @override
  void didChangeTop(Route topRoute, Route? previousTopRoute) {
    super.didChangeTop(topRoute, previousTopRoute);
    if (topRoute.settings.name == _shellRouteName) {
      final index = _shellNavigatorKey.currentState?.currentIndex;
      if (index != null) {
        Future(() => _refreshTabView(ref, index));
      }
    }
  }

  void _refreshTabView(Ref ref, int index) {
    logger.d('Router: back to tab $index');
    switch (index) {
      case 0:
        // back to home page
        ref
          ..invalidate(apiGetAssetsInfoProvider)
          ..invalidate(unreadNoteListProvider);
      case 1:
        // back to me page
        ref.read(meProvider.notifier).reload();
      // ref.invalidate(apiBakongLinkAccountInfoProvider);
      default:
    }
  }
}
