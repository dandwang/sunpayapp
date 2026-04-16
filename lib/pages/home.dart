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
import 'pin_code_verify.dart';
import '/modules/theme/providers.dart';
import '/providers/cost_of_living.dart';
import '/utils/locations.dart';
import '/widgets/scaffolds.dart';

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
    final topView = Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: const AssetImage('assets/home_bg.png'),
          fit: BoxFit.fitWidth,
          alignment: Alignment.topCenter,
          onError: (_, _) {}
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: const SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Logo(),
            SizedBox(height: 4),
            CarouselNotes(),
            SizedBox(height: 16),
            _AssetWithBakongQrCode(),
            SizedBox(height: 16),
            _MainButtons(),
          ],
        ),
      ),
    );
    return AppScaffold(
      // useInverse: true,
      useSafeArea: false,
      body: RefreshIndicator(
        edgeOffset: kToolbarHeight,
        onRefresh: () async {
          ref
            ..read(meProvider.notifier).reload()
            ..invalidate(apiGetAssetsInfoProvider)
            ..invalidate(apiGetPermissionsProvider)
            ..invalidate(unreadNoteListProvider)
            ..invalidate(_bannerListProvider);
        },
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            topView,
            SafeArea(
              top: false,
              child: Column(
                children: [
                  const SizedBox(height: 14),
                  _LivingServiceButtons(),
                  const SizedBox(height: 16),
                  const _CarouselBanners(),
                  const SizedBox(height: 24,)
                ],
              ),
            ),
          ],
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
    Color textColor,
  ) {
    Widget textLabel = AppText(
      visible ? '\$${assetsInfo?.totalBalance ?? "--"}' : '******',
      color: textColor,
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
    final appTheme = ref.watch(appThemeProvider);
    final titleColor = appTheme.colorScheme.onInverseSurface;
    final subtitleColor = appTheme.colorScheme.onInverseSurface;
    final assetColor = appTheme.colorScheme.onSurfaceVariant;

    final me = ref.watch(meProvider).value;
    final assetVisibleProvider = boolValueProvider(BoolValueClan.assetVisible);
    final assetVisible = ref.watch(assetVisibleProvider);
    final assetsInfo = ref.watch(apiGetAssetsInfoProvider);
    final assetsTextLabel = buildAssetTextLabel(
      assetsInfo.value,
      assetVisible,
      false,
      subtitleColor
    );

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
                    color: titleColor,
                    size: AppFontSize.small,
                  ),
                  Row(
                    children: [
                      AppText(
                        me?.displayedAccount ?? User.noAccount,
                        color: subtitleColor,
                        size: AppFontSize.medium,
                        weight: AppFontWeight.semiBold,
                      ),
                      CopyToClipboardButton(me?.account ?? '', color: titleColor,),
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
                        color: assetColor,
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
                        color: titleColor,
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
                          colorFilter: ColorFilter.mode(
                            titleColor,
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
        const SizedBox(height: 220),
        const Positioned(left: 0, bottom: 0, right: 0, child: _BakongQrCode()),
        assetView,
      ],
    );
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: child,
    );
  }
}

class _BakongQrCode extends ConsumerWidget {
  const _BakongQrCode();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).value;
    final permissions = ref.watch(apiGetPermissionsProvider).value;
    final child = Container(
      height: 65,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/home_qrcode_bg.png'),
          fit: BoxFit.fill,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 16,),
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
    final me = ref.watch(meProvider).value;
    final isNormalUser = me != null && !me.isReviewer;
    final hideEntries = !isNormalUser || isBuildingForHuaweiStore;
    final permissions = ref.watch(apiGetPermissionsProvider).value;
    final itemWidth = ((MediaQuery.of(context).size.width - 32) / 3) * 0.8;
    final verticalLine = DottedLine(
      direction: Axis.vertical,
      lineLength: itemWidth,
      dashLength: 2,
      dashGapLength: 1,
      dashColor: AppColors.greyEE,
      lineThickness: 0.5,
    );
    final horizontalLine = DottedLine(
      lineLength: itemWidth,
      dashLength: 2,
      dashGapLength: 1,
      dashColor: AppColors.greyEE,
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
    final cardsButton = _GridButton(
      label: context.t.finance.card,
      assetName: 'home_cards',
      onPressed: () async {
        showToast(t.common.comingSoon);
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
      isNew: false,
      label: context.t.customerService.self,
      assetName: 'home_help',
      onPressed: () {
        showCustomerService(context);
      },
    );
    final buttons = hideEntries
        ? [
            transferButton,
            billButton,
            serviceButton,
            cardsButton,
            const SizedBox.shrink(),
            const SizedBox.shrink(),
          ]
        : [
            transferButton,
            exchangeButton,
            thunesButton,
            billButton,
            serviceButton,
            cardsButton,
          ];
    final child = Column(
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
    return Card(
      elevation: 0,
      child: child,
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
          spacing: 7,
          mainAxisAlignment: MainAxisAlignment.center,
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

class _LivingServiceButtons extends ConsumerStatefulWidget {
  @override
  ConsumerState<ConsumerStatefulWidget> createState() {
    return _LivingServiceButtonsState();
  }
}

class _LivingServiceButtonsState extends ConsumerState<_LivingServiceButtons> {
  final ScrollController scrollController = ScrollController();

  void onTap(WidgetRef ref, int index) async {
    switch (index) {
      case 0: // WOWNOW
        try {
          showLoading();
          await enableLocationService();
          final url = await ref.read(
            apiGetH5UrlProvider(H5UrlType.WOWNOW).future,
          );
          if (!ref.context.mounted) return;
          ref.context.pushNamed(
            AppRoute.embeddedWeb.name,
            queryParameters: {AppRouteQueryParameter.url.name: url},
          );
        } catch (e) {
          showErrorToast(e);
        } finally {
          hideLoading();
        }
      case 1: //eSIM
        try {
          showLoading();
          final url = await ref.read(
            apiGetH5UrlProvider(H5UrlType.NEOLINKS).future,
          );
          if (!context.mounted) return;
          // ignore: use_build_context_synchronously
          context.pushNamed(
            AppRoute.embeddedWeb.name,
            queryParameters: {AppRouteQueryParameter.url.name: url},
          );
        } catch (e) {
          showErrorToast(e);
        } finally {
          hideLoading();
        }
        break;
      case 2: // 话费
        ref.context.pushNamed(AppRoute.phoneBill.name);
      case 3: // 电费
        try {
          showLoading();
          final config = await ref.read(getElecBillConfigProvider.future);
          if (!ref.context.mounted) return;
          if (!config.status) return prevent(ref.context);
          ref.context.pushNamed(AppRoute.elecBill.name);
        } catch (e) {
          return showErrorToast(e);
        } finally {
          hideLoading();
        }
      case 4: // 水费
        try {
          showLoading();
          final config = await ref.read(getWaterBillConfigProvider.future);
          if (!ref.context.mounted) return;
          if (!config.status) return prevent(ref.context);
          ref.context.pushNamed(AppRoute.waterBill.name);
        } catch (e) {
          return showErrorToast(e);
        } finally {
          hideLoading();
        }
      default:
    }
  }

  void prevent(BuildContext context) {
    showAppDialog(
      context: context,
      titleText: t.common.tips,
      contentText: t.costOfLiving.disabledFeature,
      confirmButtonText: t.common.confirm,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ref.watch(appThemeProvider).colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = (screenWidth - 32 - 30) / 4;
    final buttonAssets = [
      'assets/life_service_wownow.png',
      'assets/life_service_esim.png',
      'assets/life_mobile.png',
      'assets/life_electricity.png',
      'assets/life_water.png',
    ];
    final buttonTitles = [
      t.life.wownow,
      'eSIM',
      context.t.life.mobile,
      context.t.life.electricity,
      context.t.life.water,
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 5, right: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(t.life.title),
                GestureDetector(
                  child: Row(
                    spacing: 2,
                    children: [
                      Icon(Icons.grid_view_rounded, color: AppColors.primary),
                      Text(
                        t.common.more,
                        style: TextStyle(color: AppColors.primary, fontWeight: .bold),
                      ),
                    ],
                  ),
                  onTap: () {
                    context.pushNamed(AppRoute.life.name);
                  },
                ),
              ],
            ),
          ),
          IntrinsicHeight(
            child: SingleChildScrollView(
              padding: EdgeInsets.zero,
              controller: scrollController,
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 10,
                children: List.generate(buttonTitles.length, (index) {
                  return GestureDetector(
                    onTap: () => onTap(ref, index),
                    child: SizedBox(
                      width: buttonWidth,
                      child: _LivingServiceButton(
                        buttonTitles[index],
                        buttonAssets[index],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: scrollController,
            builder: (_, _) {
              if (!scrollController.hasClients || !scrollController.position.hasContentDimensions) {
                return const SizedBox.shrink();
              }
              final deltaX = scrollController.offset / scrollController.position.maxScrollExtent;
              final offsetX = deltaX * 2 - 1;
              return Center(
                child: Container(
                  width: 60,
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: colorScheme.surface,
                  ),
                  child: Align(
                    alignment: Alignment(offsetX, 0),
                    child: Container(
                      width: 30,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: AppColors.primary
                      ),
                    ),
                  ),
                ),
              );
            },
          )
        ],
      ),
    );
  }
}

class _LivingServiceButton extends ConsumerWidget {
  const _LivingServiceButton(this.title, this.assetName);
  final String title;
  final String assetName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeData = ref.watch(appThemeProvider);

    return Container(
      decoration: BoxDecoration(
        color: themeData.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        // mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(assetName, height: 40,),
          Text(
            title,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          )
        ],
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
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
