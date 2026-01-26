import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/cost_of_living.dart';
import '../utils/colors.dart';
import '../utils/dialogs.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';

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
            children: [
              ListTile(
                horizontalTitleGap: 0,
                leading: Image.asset('assets/life_payment.png'),
                title: Text(t.life.title),
              ),
              _EquantListView(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 4,
                totalLength: MediaQuery.of(context).size.width,
                separatorLength: 2,
                itemBuilder: (_, i) => _LifeButton(i),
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

class _LifeButton extends ConsumerWidget {
  final int index;

  const _LifeButton(this.index);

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
