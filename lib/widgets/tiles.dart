import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/widgets/images.dart';
import 'package:sunpay/widgets/wrappers.dart';

import '../common/utils/text.dart';
import '../models/asset.dart';
import '../models/bill.dart';
import '../models/order.dart';
import '../utils/colors.dart';
import '../utils/routes.dart';
import '../utils/sheets.dart';
import 'album.dart';
import 'sheets.dart';

class LoadMoreTile extends StatelessWidget {
  const LoadMoreTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20.0),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }
}

class OrderTile extends StatelessWidget {
  final Order order;

  const OrderTile(this.order, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        color: Colors.blueGrey,
        width: 60,
        height: 60,
        child: CachedNetworkImage(imageUrl: order.thumbnail),
      ),
      title: Text('${order.id} ${order.title}'),
      onTap: () {
        context.pushNamed(AppRoute.orderDetail.name);
      },
    );
  }
}

class DailyBillTile extends StatelessWidget {
  final DailyBill dailyBill;

  const DailyBillTile(this.dailyBill, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          alignment: Alignment.centerLeft,
          child: Text(dailyBill.dateDescription),
        ),
        BoxWrapper(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: _tiles(context)),
        ),
      ],
    );
  }

  List<Widget> _tiles(BuildContext context) {
    List<Widget> joined = [];
    for (var i = 0; i < dailyBill.items.length; i++) {
      final item = dailyBill.items[i];
      joined.add(_tile(context, item));
      if (i != dailyBill.items.length - 1) {
        joined.add(const AppDivider());
      }
    }
    return joined;
  }

  Widget _tile(BuildContext context, BillItem bill) {
    final amountColor = switch (bill.direction) {
      TxDirection.out => AppColors.primary,
      _ => AppColors.text,
    };
    final amountPrefix = switch (bill.direction) {
      TxDirection.out => '-',
      _ => '',
    };
    return ListTile(
      title: Text(bill.title),
      trailing: makeText(
        '$amountPrefix\$${bill.amount}',
        color: amountColor,
        size: AppFontSize.large,
        weight: AppFontWeight.semiBold,
      ),
      onTap: () {
        showSheet(
          context,
          builder: (_) => BillDetailSheet(bill: bill),
        );
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder: (BuildContext context) => AlbumBillDetail(bill: bill),
        //   ),
        // );
      },
    );
  }
}

class AssetTile extends ConsumerWidget {
  final _showBalanceNotifier = ValueNotifier(false);
  final Asset asset;

  AssetTile(this.asset, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        context.pushNamed(AppRoute.assetBillList.name, extra: asset);
      },
      child: BoxWrapper(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            ListTile(
              leading: UriImage(asset.icon, size: 36),
              title: Text(asset.symbol),
            ),
            ValueListenableBuilder(
              valueListenable: _showBalanceNotifier,
              builder: (_, showBalance, _) {
                return ListTile(
                  title: Text.rich(
                    TextSpan(
                      text: '余额：',
                      style: makeTextStyle(
                        size: AppFontSize.medium,
                        weight: AppFontWeight.medium,
                      ),
                      children: [
                        TextSpan(
                          text: showBalance ? asset.balance ?? '--' : '******',
                          style: makeTextStyle(
                            fontSize: 24,
                            weight: AppFontWeight.medium,
                          ),
                        ),
                        const WidgetSpan(child: SizedBox(width: 4)),
                        TextSpan(
                          text: asset.symbol,
                          style: makeTextStyle(
                            color: AppColors.grey21.withAlpha(128),
                            size: AppFontSize.medium,
                            weight: AppFontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  trailing: IconButton(
                    onPressed: () {
                      _showBalanceNotifier.value = !showBalance;
                    },
                    icon: SvgPicture.asset(
                      showBalance
                          ? 'assets/eye_opened.svg'
                          : 'assets/eye_closed.svg',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
    ;
  }
}

class AppLeftRightRow extends StatelessWidget {
  final Widget left;
  final Widget? right;
  final EdgeInsets? padding;
  final double spacing;

  const AppLeftRightRow({
    super.key,
    required this.left,
    this.right,
    this.padding,
    this.spacing = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          left,
          SizedBox(width: spacing),
          if (right != null) Expanded(child: right!),
        ],
      ),
    );
  }
}

class AppListTile extends StatelessWidget {
  final Widget? leading;
  final String? leadingImage;
  final Widget? title;
  final String? titleText;
  final Widget? trailing;
  final String? trailingText;
  final bool? hasDetail;
  final VoidCallback? onTap;

  const AppListTile({
    super.key,
    this.leading,
    this.leadingImage,
    this.title,
    this.titleText,
    this.trailing,
    this.trailingText,
    this.hasDetail,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasTrailingText = trailingText?.isNotEmpty ?? false;
    final hasTrailingDetail = hasDetail ?? false;
    return ListTile(
      leading:
          leading ??
          ((leadingImage?.isNotEmpty ?? false)
              ? Image.asset(leadingImage!)
              : null),
      title:
          title ?? ((titleText?.isNotEmpty ?? false) ? Text(titleText!) : null),
      trailing:
          trailing ??
          (hasTrailingText || hasTrailingDetail
              ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasTrailingText)
                    makeText(trailingText!, size: AppFontSize.mediumSmall),
                  if (hasTrailingDetail) const TileTrailingArrow(),
                ],
              )
              : null),
      onTap: onTap,
    );
  }
}

class AppDivider extends StatelessWidget {
  final EdgeInsets? margin;
  final EdgeInsets? padding;
  final Color? color;
  final double? height;

  const AppDivider({
    super.key,
    this.margin,
    this.padding,
    this.color,
    this.height = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      color: color ?? AppColors.divider,
      height: height,
    );
  }
}

class AppDottedLine extends StatelessWidget {
  const AppDottedLine({super.key});

  @override
  Widget build(BuildContext context) {
    return const DottedLine(dashColor: Colors.grey);
  }
}

class TileTrailingArrow extends StatelessWidget {
  const TileTrailingArrow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Icon(Icons.keyboard_arrow_right, color: AppColors.greyA3);
  }
}
