import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import '../common/widgets/custom_safe_area.dart';
import '../extensions/date_time2.dart';
import '../extensions/generics.dart';
import '../i18n/strings.g.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../widgets/images.dart';
import './buttons.dart';

/// 订单状态界面
class OrderStatusItem {
  final String? label;
  final String? value;
  final String? copyValue;
  final bool hasCopy;
  final void Function(String value)? onTap;

  const OrderStatusItem({
    this.label,
    this.value,
    this.copyValue,
    this.hasCopy = false,
    this.onTap,
  });

  bool get allowTap => onTap != null;
  bool get allowCopy => (hasCopy && value != null) || copyValue != null;
}

class OrderStatusHeader extends StatelessWidget {
  final String title;
  final Color titleColor;
  final String? subtitle;
  final Color subtitleColor;
  final String? amount;
  final Color amountColor;
  final String? currency;
  final Color? currencyColor;
  final DateTime? dateTime;
  final Color dateTimeColor;

  const OrderStatusHeader({
    super.key,
    required this.title,
    this.titleColor = AppColors.grey21,
    this.subtitle,
    this.subtitleColor = AppColors.greyBB,
    this.amount,
    this.amountColor = AppColors.red,
    this.currency,
    this.currencyColor,
    this.dateTime,
    this.dateTimeColor = AppColors.greyBB,
  });

  @override
  Widget build(BuildContext context) {

    return Column(
      spacing: 3,
      mainAxisSize: .min,
      mainAxisAlignment: .center,
      children: [
        Text(title, style: .new(fontSize: 20, color: titleColor, fontWeight: .w600)),
        Row(
          spacing: 3,
          crossAxisAlignment: .end,
          mainAxisAlignment: .center,
          children: [
            if (amount != null) Text(amount!, style: .new(fontSize: 24, color: amountColor, fontWeight: .w600)),
            if (currency != null) Text(currency!, style: .new(fontSize: 20, color: currencyColor ?? amountColor, fontWeight: .w600)),
          ],
        ),
        if (subtitle != null) Text(subtitle!, style: .new(fontSize: 14, color: subtitleColor, fontWeight: .w400)),
        if (dateTime != null) Text(dateTime!.format('y-M-d H:m'), style: .new(fontSize: 14, color: dateTimeColor, fontWeight: .w600)),
      ],
    );
  }
}

class OrderStatusFooter extends StatelessWidget {
  final List<OrderStatusItem> items;
  final Widget Function(OrderStatusItem item)? labelBuilder;
  final Widget Function(OrderStatusItem item)? valueBuilder;

  const OrderStatusFooter({
    super.key,
    this.items = const [],
    this.labelBuilder,
    this.valueBuilder,
  });

  @override
  Widget build(BuildContext context) {

    return ListView(
      shrinkWrap: true,
      children: [
        for (final (index, item) in items.indexed) Padding(
          padding: const .only(bottom: 15),
          child: Column(
            spacing: 15,
            mainAxisSize: .min,
            children: [
              Row(
                spacing: 10,
                mainAxisAlignment: .spaceBetween,
                children: [
                  item.label.letWidget((it) => labelBuilder?.call(item) ?? Text(it, style: const .new(fontSize: 13, color: AppColors.grey99))),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => item.value.let((it) => item.onTap?.call(it)),
                      child: item.value.letWidget((it) => valueBuilder?.call(item) ?? Text(it, /* overflow: .ellipsis, */ textAlign: .right, style: .new(fontSize: 13, fontWeight: item.allowTap ? .bold : .w500, color: item.allowTap ? AppColors.primary : AppColors.grey21))),
                    ),
                  ),
                  if (item.allowCopy) GestureDetector(
                    onTap: () => item.value.let((it) {
                      Clipboard.setData(ClipboardData(text: item.copyValue ?? it));
                      showToast(t.system.copiedToClipboard);
                    }),
                    child: SvgPicture.asset(
                      'assets/copy_to_clipboard.svg',
                      width: 32,
                      colorFilter: const ColorFilter.mode(
                        AppColors.primary,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ],
              ),
              if (index != items.length - 1) Divider(color: AppColors.greyC5.withValues(alpha: 0.5), height: 1),
            ],
          ),
        ),
      ],
    );
  }
}

class OrderStatusCard extends StatelessWidget {
  final String? asset;
  final OrderStatusHeader? header;
  final OrderStatusFooter? footer;
  final Widget? additional;
  // final void Function()? onCompleted;
  final Widget? action;
  final bool useSafeArea;
  final bool hasBack;

  const OrderStatusCard({
    super.key,
    this.asset,
    this.header,
    this.footer,
    this.additional,
    this.action,
    this.useSafeArea = false,
    this.hasBack = false,
  });

  OrderStatusCard.succeed({
    super.key,
    this.asset = 'assets/payment_succeed.png',
    this.additional,
    this.action,
    this.useSafeArea = false,
    this.hasBack = false,
    required String title,
    Color titleColor = AppColors.grey21,
    String? subtitle,
    Color subtitleColor = AppColors.grey21,
    String? amount,
    Color amountColor = AppColors.red,
    String? currency,
    Color? currencyColor,
    DateTime? dateTime,
    Color dateTimeColor = AppColors.greyBB,
    List<OrderStatusItem> items = const [],
    Widget Function(OrderStatusItem item)? labelBuilder,
    Widget Function(OrderStatusItem item)? valueBuilder,
  }):
  header = OrderStatusHeader(
    title: title,
    titleColor: titleColor,
    subtitle: subtitle,
    subtitleColor: subtitleColor,
    amount: amount,
    amountColor: amountColor,
    currency: currency,
    currencyColor: currencyColor,
    dateTime: dateTime,
    dateTimeColor: dateTimeColor,
  ),
  footer = OrderStatusFooter(
    items: items,
    labelBuilder: labelBuilder,
    valueBuilder: valueBuilder,
  );

  OrderStatusCard.failed({
    super.key,
    this.asset = 'assets/payment_failed.png',
    this.additional,
    this.action,
    this.useSafeArea = false,
    this.hasBack = false,
    required String title,
    Color titleColor = AppColors.grey21,
    String? subtitle,
    Color subtitleColor = AppColors.greyBB,
    List<OrderStatusItem> items = const [],
    Widget Function(OrderStatusItem item)? labelBuilder,
    Widget Function(OrderStatusItem item)? valueBuilder,
  }):
  header = OrderStatusHeader(
    title: title,
    titleColor: titleColor,
    subtitle: subtitle,
    subtitleColor: subtitleColor,
  ),
  footer = items.isNotEmpty ? OrderStatusFooter(
    items: items,
    labelBuilder: labelBuilder,
    valueBuilder: valueBuilder,
  ) : null;

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: hasBack ? AppBar() : null,
      resizeToAvoidBottomInset: true,
      body: ColoredBox(
        color: AppColors.greyF8,
        child: CustomSafeArea.all(
          isSafe: useSafeArea,
          child: Column(
            spacing: 20,
            mainAxisAlignment: .spaceBetween,
            children: [
              Flexible(
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Container(
                      padding: const .only(left: 23.5, right: 23.5, top: 23, bottom: 54),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: .vertical(top: .circular(16), bottom: .elliptical(16, 20)),
                      ),
                      child: Column(
                        spacing: 10,
                        mainAxisSize: .min,
                        mainAxisAlignment: .center,
                        children: [
                          UriImage(asset, size: 52),
                          if (header != null) header!,
                        ],
                      ),
                    ),
                    if (footer != null) const Padding(
                      padding: .symmetric(horizontal: 16),
                      child: DottedLine(
                        dashLength: 8,
                        dashGapLength: 8,
                        dashColor: AppColors.greyD5,
                        lineThickness: 0.5,
                      ),
                    ),
                    if (footer != null) Flexible(
                      child: Container(
                      padding: const .symmetric(vertical: 18, horizontal: 10),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: .vertical(bottom: .circular(16), top: .elliptical(16, 20)),
                      ),
                      child: footer,
                    ),
                    ),
                  ],
                ),
              ),
              Column(
                spacing: 1,
                children: [
                  if (additional != null) additional!,
                  action ?? FractionallySizedBox(
                    widthFactor: 1,
                    child: ActionButton(
                      margin: .zero,
                      text: t.common.done,
                      onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}