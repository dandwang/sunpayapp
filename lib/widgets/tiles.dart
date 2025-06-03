import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../common/utils/text.dart';
import '../models/order.dart';
import '../utils/colors.dart';
import '../utils/routes.dart';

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
    this.color = AppColors.divider,
    this.height = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      color: color,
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
