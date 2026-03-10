import 'package:carousel_slider/carousel_slider.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../common/extensions/async_value.dart';
import '../common/providers/values.dart';
import '../i18n/strings.g.dart';
import '../models/advertisement.dart';
import '../models/app_update.dart';
import '../models/assets.dart';
import '../models/user.dart';
import '../models/web.dart';
import '../modules/internal_message/providers.dart';
import '../modules/internal_message/widgets.dart';
import '../providers/apis.dart';
import '../providers/app_update.dart';
import '../providers/local_auth.dart';
import '../providers/me.dart';
import '../providers/shared_preferences.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/dialogs.dart';
import '../utils/local_auth.dart';
import '../utils/overlays.dart';
import '../utils/permissions.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../widgets/dialogs.dart';
import '../widgets/images.dart';
import '../widgets/text.dart';
import 'customer_service.dart';
import 'kyc.dart';
import 'pin_code_verify.dart';

String? _checkedLatestAppVersion;
final _bannerListProvider = apiGetAdvertisementListProvider(type: 2);

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _isAppUpdateDialogShowing = false;

  @override
  void initState() {
    super.initState();

    Future(() async {
      final appLockEnabled = await ref.read(appLockEnabledProvider.future);
      final shouldAuth = ref.read(shouldAuthOnHomePageProvider);
      if (appLockEnabled && shouldAuth) {
        lockScreen();
      }
    });

    ref.listenManual(appUpdateProvider, (_, asyncValue) async {
      if (!asyncValue.ready) return;
      final appUpdateInfo = asyncValue.requireValue;
      final appUpdate = appUpdateInfo.appUpdate;
      if (appUpdate == null) return;
      if (_checkedLatestAppVersion == appUpdate.latestVersion) return;
      _checkedLatestAppVersion = appUpdate.latestVersion;
      if (appUpdateInfo.type != AppUpdateType.no) {
        if (_isAppUpdateDialogShowing) return;
        _isAppUpdateDialogShowing = true;
        await showAppUpdateDialog(appUpdateInfo: appUpdateInfo);
        _isAppUpdateDialogShowing = false;
      }
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(toolbarHeight: 0, surfaceTintColor: Colors.transparent),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref
              ..read(meProvider.notifier).reload()
              ..invalidate(apiGetAssetsInfoProvider)
              ..invalidate(apiGetPermissionsProvider)
              ..invalidate(unreadNoteListProvider)
              ..invalidate(_bannerListProvider);
          },
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              const _Logo(),
              const SizedBox(height: 4),
              const CarouselNotes(),
              const SizedBox(height: 16),
              const _AssetWithBakongQrCode(),
              const _MainButtons(),
              const SizedBox(height: 4),
              const _CarouselBanners(),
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
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Image.asset('assets/home_logo.png'),
          const Spacer(),
          const NoteIconButton(),
        ],
      ),
    );
  }
}

class _AssetWithBakongQrCode extends ConsumerWidget {
  const _AssetWithBakongQrCode();

  Widget buildAssetTextLabel(
    AssetsInfo? assetsInfo,
    bool visible,
    bool loading,
  ) {
    Widget textLabel = AppText(
      visible ? '\$${assetsInfo?.totalBalance ?? "--"}' : '******',
      color: Colors.white,
      fontSize: 24,
      weight: AppFontWeight.semiBold,
    );
    if (loading) {
      textLabel = Row(
        spacing: 5,
        children: [
          textLabel,
          CircularProgressIndicator(
            strokeWidth: 1,
            constraints: BoxConstraints.tight(const Size(10, 10)),
          ),
        ],
      );
    }
    return textLabel;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).value;
    final assetVisibleProvider = boolValueProvider(BoolValueClan.assetVisible);
    final assetVisible = ref.watch(assetVisibleProvider);
    final assetsInfo = ref.watch(apiGetAssetsInfoProvider);
    final assetsTextLabel = switch (assetsInfo) {
      AsyncValue(isLoading: true) => buildAssetTextLabel(
        null,
        assetVisible,
        true,
      ),
      AsyncValue(:final value) => buildAssetTextLabel(
        value,
        assetVisible,
        false,
      ),
    };

    final assetView = Container(
      height: 172,
      padding: const EdgeInsets.only(left: 16),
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
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  AppText(
                    context.t.user.account,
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
                      Image.asset('assets/asset_overview.png'),
                      AppText(
                        context.t.finance.asset.self,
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
                        context.t.finance.asset.convertedBalance,
                        color: _titleColor,
                        size: AppFontSize.small,
                      ),
                      InkWell(
                        onTap: () async {
                          if (!assetVisible) {
                            final pinCode = await showPinCodeVerify(
                              ref,
                              isViewMode: true,
                            );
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
                  assetsTextLabel,
                ],
              ),
            ],
          ),
        ],
      ),
    );
    final child = Stack(
      children: [
        const SizedBox(height: 237),
        const Positioned(left: 0, bottom: 15, right: 0, child: _BakongQrCode()),
        assetView,
      ],
    );
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: child,
    );
  }

  Color get _titleColor => Colors.white.withAlpha(102);
}

class _BakongQrCode extends ConsumerWidget {
  const _BakongQrCode();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).value;
    final permissions = ref.watch(apiGetPermissionsProvider).value;
    final child = Container(
      height: 96,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/home_bk_bg.png'),
          fit: BoxFit.fill,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
      ),
      child: Column(
        children: [
          const Expanded(child: SizedBox()),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/home_receive_qrcode.png'),
                const SizedBox(width: 8),
                Text(
                  t.receiveQrcode.self,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return CupertinoButton(
      padding: EdgeInsets.zero,
      child: child,
      onPressed: () {
        final isReady = checkIfUserPermissionReady(me, permissions);
        if (!isReady) return;
        if (!me!.isKYCed) {
          showGoKycDialog(context);
          return;
        }
        if (!permissions!.bakongIngress) {
          showAppDialog(
            context: context,
            titleText: context.t.common.tips,
            contentText: context.t.finance.unavailableFunction,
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
    final lifeHasNewProvider = valueProvider<bool>(
      'lifeHasNew',
      initialValue: ref.read(sharedPrefsProvider).lifeHasNew,
    );
    final me = ref.watch(meProvider).value;
    final isNormalUser = me != null && !me.isReviewer;
    final hideEntries = !isNormalUser && isBuildingForHuaweiStore;
    final permissions = ref.watch(apiGetPermissionsProvider).value;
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
    final transferButton = _GridButton(
      label: context.t.transfer.self,
      assetName: 'home_transfer',
      onPressed: () {
        context.pushNamed(AppRoute.transfer.name);
      },
    );
    final exchangeButton = _GridButton(
      label: context.t.exchange.self,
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
        if (!context.mounted) return;
        context.pushNamed(AppRoute.exchange.name);
      },
    );
    final thunesButton = _GridButton(
      label: context.t.thunes.self,
      assetName: 'home_thunes',
      onPressed: () async {
        final isReady = checkIfUserPermissionReady(me, permissions);
        if (!isReady) return;
        final passed = await checkKycPermission(
          context,
          me!,
          UserOperation.thunesWithdraw,
          permissions!,
        );
        if (!passed) return;
        if (!context.mounted) return;
        context.pushNamed(AppRoute.thunesEntry.name);
      },
    );
    final lifeButton = _GridButton(
      isNew: ref.watch(lifeHasNewProvider),
      label: t.life.title,
      assetName: 'home_life',
      onPressed: () async {
        if (me == null) {
          showToast(t.error.common.tryLater);
          return;
        }
        if (!me.isKYCed) {
          showKycAuth(context);
          return;
        }
        context.pushNamed(AppRoute.life.name);
        // 清除本地生活 new 标识
        ref.read(lifeHasNewProvider.notifier).set(false);
        ref.read(sharedPrefsProvider).setLifeHasNew(false);
      },
    );
    final billButton = _GridButton(
      label: context.t.bill.self,
      assetName: 'home_bills',
      onPressed: () {
        context.pushNamed(AppRoute.billList.name);
      },
    );
    final serviceButton = _GridButton(
      label: context.t.customerService.self,
      assetName: 'home_help',
      onPressed: () {
        showCustomerService(context);
      },
    );
    final buttons = hideEntries
        ? [
            transferButton,
            lifeButton,
            billButton,
            serviceButton,
            const SizedBox.shrink(),
            const SizedBox.shrink(),
          ]
        : [
            transferButton,
            exchangeButton,
            thunesButton,
            lifeButton,
            billButton,
            serviceButton,
          ];
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: buttons[0]),
            verticalLine,
            Expanded(child: buttons[1]),
            verticalLine,
            Expanded(child: buttons[2]),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [horizontalLine, horizontalLine, horizontalLine],
        ),
        Row(
          children: [
            Expanded(child: buttons[3]),
            verticalLine,
            Expanded(child: buttons[4]),
            verticalLine,
            Expanded(child: buttons[5]),
          ],
        ),
      ],
    );
  }
}

class _GridButton extends StatelessWidget {
  const _GridButton({
    required this.label,
    required this.assetName,
    required this.onPressed,
    this.isNew,
  });
  final String label;
  final String assetName;
  final VoidCallback onPressed;
  final bool? isNew;

  @override
  Widget build(BuildContext context) {
    final img = Image.asset('assets/$assetName.png');
    final image = isNew ?? false
        ? Badge(
            backgroundColor: const Color(0xFFFF6D6D),
            textStyle: const TextStyle(fontSize: 10),
            label: const Text('NEW'),
            child: img,
          )
        : img;
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      child: AspectRatio(
        aspectRatio: 1,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            image,
            Text(
              label,
              style: const TextStyle(color: AppColors.grey21, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _CarouselBanners extends ConsumerStatefulWidget {
  const _CarouselBanners();

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _CarouselBannersState();
}

class _CarouselBannersState extends ConsumerState<_CarouselBanners> {
  var activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    final ads = ref.watch(_bannerListProvider).value;
    final interval = ref.watch(apiGetHomeAdvertisementIntervalProvider).value;
    return ads?.isNotEmpty ?? false
        ? _banners(ads!, interval)
        : const SizedBox.shrink();
  }

  Widget _banners(List<Advertisement> ads, Duration? interval) {
    final scrollable = ads.length > 1;
    final carousel = Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.hardEdge,
      child: CarouselSlider(
        options: CarouselOptions(
          height: 100,
          viewportFraction: 1,
          enableInfiniteScroll: scrollable,
          autoPlay: scrollable,
          autoPlayInterval: interval ?? const Duration(seconds: 2),
          onPageChanged: (index, _) {
            setState(() {
              activeIndex = index;
            });
          },
        ),
        items: ads.map((ad) => _advertisement(ad)).toList(),
      ),
    );
    final dotIndicator = Positioned(
      left: 0,
      right: 0,
      bottom: 6,
      child: Center(
        child: AnimatedSmoothIndicator(
          activeIndex: activeIndex,
          count: ads.length,
          effect: const ExpandingDotsEffect(
            expansionFactor: 2,
            dotWidth: 8,
            dotHeight: 8,
            activeDotColor: Colors.white,
          ),
        ),
      ),
    );
    return scrollable ? Stack(children: [carousel, dotIndicator]) : carousel;
  }

  Widget _advertisement(Advertisement ad) {
    return InkWell(
      onTap: () async {
        final jumpUriString = ad.jumpUrl;
        final html = ad.content;
        if (jumpUriString != null && jumpUriString.isNotEmpty) {
          final uri = Uri.parse(jumpUriString);
          launchUrl(uri);
        } else if (html != null && html.isNotEmpty) {
          context.pushNamed(
            AppRoute.web.name,
            extra: WebInfo(title: ad.title, html: html),
          );
        }
      },
      child: SizedBox(
        width: double.infinity,
        child: FittedBox(fit: BoxFit.fill, child: UriImage(ad.imageUrl)),
      ),
    );
  }
}
