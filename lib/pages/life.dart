import 'package:carousel_slider/carousel_slider.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n/strings.g.dart';
import '../models/advertisement.dart';
import '../models/web.dart';
import '../providers/apis.dart';
import '../providers/cost_of_living.dart';
import '../utils/colors.dart';
import '../utils/dialogs.dart';
import '../utils/locations.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../widgets/images.dart';

class LifePage extends ConsumerWidget {
  const LifePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/life_background.png'),
          fit: .fill,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: Text(
            t.life.title,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.transparent,
        ),
        body: SafeArea(
          child: ListView(
            // padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: _CarouselBanners(),
              ),
              ListTile(
                horizontalTitleGap: 0,
                leading: Image.asset('assets/life_payment.png'),
                title: Text(t.life.payment),
              ),
              _EquantListView(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 4,
                totalLength: MediaQuery.of(context).size.width,
                separatorLength: 2,
                itemBuilder: (_, i) => _PaymentButton(i),
                separatorBuilder: (_, i) => Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: const DottedLine(
                    direction: Axis.vertical,
                    dashLength: 2,
                    dashColor: AppColors.greyD5,
                    lineThickness: 1,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                horizontalTitleGap: 0,
                leading: Image.asset('assets/life_service.png'),
                title: Text(t.life.service),
              ),
              _EquantListView(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 4,
                totalLength: MediaQuery.of(context).size.width,
                separatorLength: 2,
                itemBuilder: (_, i) => _ServiceButton(i),
                separatorBuilder: (_, i) => Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: const DottedLine(
                    direction: Axis.vertical,
                    dashLength: 2,
                    dashColor: AppColors.greyD5,
                    lineThickness: 1,
                  ),
                ),
              ),
            ],
          ),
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
    final ads = ref.watch(apiGetAdvertisementListProvider(type: 3)).value;
    // final interval = ref.watch(apiGetHomeAdvertisementIntervalProvider).value;
    return ads?.isNotEmpty ?? false
        ? _banners(ads!, const Duration(seconds: 3))
        : const SizedBox.shrink();
  }

  Widget _banners(List<Advertisement> ads, Duration? interval) {
    final scrollable = ads.length > 1;
    final carousel = Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.hardEdge,
      child: CarouselSlider(
        options: CarouselOptions(
          height: 128,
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

class _EquantListView extends StatelessWidget {
  final EdgeInsets margin;
  final int itemCount;
  final double separatorLength;
  final double totalLength;
  final Widget Function(BuildContext, int) itemBuilder;
  final Widget Function(BuildContext, int) separatorBuilder;

  const _EquantListView({
    this.margin = EdgeInsets.zero,
    required this.itemCount,
    required this.totalLength,
    required this.separatorLength,
    required this.itemBuilder,
    required this.separatorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final itemLength =
        (totalLength -
            margin.left -
            margin.right -
            (itemCount - 1) * separatorLength) /
        itemCount;
    return Container(
      margin: margin,
      height: itemLength,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          const BoxShadow(
            color: AppColors.greyD5,
            blurRadius: 4,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: .hardEdge,
      child: ListView.separated(
        scrollDirection: .horizontal,
        itemBuilder: (context, i) =>
            SizedBox(width: itemLength, child: itemBuilder(context, i)),
        separatorBuilder: (_, i) => SizedBox(
          width: separatorLength,
          child: separatorBuilder(context, i),
        ),
        itemCount: itemCount,
      ),
    );
  }
}

class _PaymentButton extends ConsumerWidget {
  final int index;

  const _PaymentButton(this.index);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (index >= 3) return Container(color: Colors.white);
    final iconString = _icon(index);
    final labelString = _label(context, index);
    return InkWell(
      onTap: () async {
        switch (index) {
          case 0: // 话费
            context.pushNamed(AppRoute.phoneBill.name);
          case 1: // 电费
            try {
              showLoading();
              final config = await ref.read(getElecBillConfigProvider.future);
              if (!context.mounted) return;
              if (!config.status) return _prevent(context);
              context.pushNamed(AppRoute.elecBill.name);
            } catch (e) {
              return showErrorToast(e);
            } finally {
              hideLoading();
            }
          case 2: // 水费
            try {
              showLoading();
              final config = await ref.read(getWaterBillConfigProvider.future);
              if (!context.mounted) return;
              if (!config.status) return _prevent(context);
              context.pushNamed(AppRoute.waterBill.name);
            } catch (e) {
              return showErrorToast(e);
            } finally {
              hideLoading();
            }
          default:
        }
      },
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            const SizedBox(height: 16),
            Image.asset(iconString),
            const SizedBox(height: 4),
            Text(labelString),
          ],
        ),
      ),
    );
  }

  String _icon(int index) => switch (index) {
    0 => 'assets/life_mobile.png',
    1 => 'assets/life_electricity.png',
    2 => 'assets/life_water.png',
    _ => throw 'Invalid Index',
  };

  String _label(BuildContext context, int index) => switch (index) {
    0 => context.t.life.mobile,
    1 => context.t.life.electricity,
    2 => context.t.life.water,
    _ => throw 'Invalid Index',
  };

  void _prevent(BuildContext context) {
    showAppDialog(
      context: context,
      titleText: t.common.tips,
      contentText: t.costOfLiving.disabledFeature,
      confirmButtonText: t.common.confirm,
    );
  }
}

class _ServiceButton extends ConsumerWidget {
  final int index;

  const _ServiceButton(this.index);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (index >= 1) return Container(color: Colors.white);
    final iconString = _icon(index);
    final labelString = _label(context, index);
    return InkWell(
      onTap: () async {
        switch (index) {
          case 0: // WOWNOW
            try {
              await getCurrentLocation();
              showLoading();
              final url = await ref.read(
                apiGetH5UrlProvider(H5UrlType.WOWNOW).future,
              );
              if (!context.mounted) return;
              context.pushNamed(
                AppRoute.embeddedWeb.name,
                queryParameters: {AppRouteQueryParameter.url.name: url},
              );
            } catch (e) {
              showErrorToast(e);
            } finally {
              hideLoading();
            }

          default:
        }
      },
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            const SizedBox(height: 16),
            Image.asset(iconString),
            const SizedBox(height: 4),
            Text(labelString),
          ],
        ),
      ),
    );
  }

  String _icon(int index) => switch (index) {
    0 => 'assets/life_service_wownow.png',
    _ => throw 'Invalid Index',
  };

  String _label(BuildContext context, int index) => switch (index) {
    0 => 'WOWNOW',
    _ => throw 'Invalid Index',
  };
}
