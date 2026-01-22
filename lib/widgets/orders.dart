import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../extensions/date_time.dart';
import '../i18n/strings.g.dart';
import '../models/order.dart';
import '../utils/colors.dart';
import 'buttons.dart';
import 'tiles.dart';

/// 订单详情顶部卡片视图
///
/// ```
/// +-------------------------------+
/// |[Asset] [Title]        [Status]|
/// |                               |
/// | [content]              [label]|
/// +-------------------------------+
/// ```
///

class OrderDetailCard extends StatelessWidget {
  const OrderDetailCard({
    super.key,
    required this.asset,
    required this.title,
    this.label,
    required this.content,
    this.dateTime,
    required this.statusText,
    required this.statusColor,
    this.backgroundColor,
  });

  /// 资源
  final String asset;

  /// 标题
  final String title;

  /// 标签
  final String? label;

  /// 内容视图
  final Widget content;

  /// 日期
  final DateTime? dateTime;

  /// 状态
  final String statusText;
  final Color statusColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    /// asset and title
    Widget header = Container(
      constraints: const BoxConstraints(minHeight: 24),
      padding: const EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        color: AppColors.greyEE,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Image.asset(asset),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              title,
              style: textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
    header = Row(
      spacing: 5,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: header),
        Text(
          statusText,
          style: textTheme.bodyMedium?.copyWith(color: statusColor),
          maxLines: 2,
          textAlign: TextAlign.right,
        ),
      ],
    );

    final footer = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: content),
        if (label != null)
          Text(
            label!,
            style: textTheme.bodyMedium?.copyWith(color: AppColors.grey99),
          ),
      ],
    );

    return Container(
      constraints: const BoxConstraints(minHeight: 98),
      margin: const EdgeInsets.symmetric(horizontal: 15),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.greyEE),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [header, footer],
      ),
    );
  }
}

List<Widget> buildExternalOrderDetailTiles(ExternalOrderDetail order) {
  const divider = Divider(
    height: 1,
    thickness: 0,
    color: AppColors.greyEE,
    indent: 15,
    endIndent: 15,
  );
  final amount = Decimal.parse(order.amount);
  final fee = Decimal.parse(order.fee);
  return [
    buildTile(t.bill.txType, t.exchange.loss),
    divider,
    buildTile(t.bill.bizNo, order.bizNo),
    divider,
    if (order.billNo != null)
      Column(children: [buildTile(t.thunes.orderId, order.billNo!), divider]),
    buildTile(t.bill.status, order.localizedStatusText),
    divider,
    buildTile(t.bill.fee, '${order.fee} ${order.currency}'),
    divider,
    buildTile(t.bill.amount, '${amount - fee} ${order.currency}'),
    divider,
    buildTile(t.thunes.createdDate, order.createTime?.ymdhm ?? '--'),
    if (order.completeTime != null)
      Column(
        children: [
          divider,
          buildTile(t.thunes.completedDate, order.completeTime?.ymdhm ?? '--'),
        ],
      ),
  ];
}

Widget buildTile(String leftText, String rightText, {String? copyText}) {
  final right = Text(
    rightText,
    style: const TextStyle(fontSize: 15),
    textAlign: TextAlign.end,
  );
  return LeftRightTile(
    padding: const EdgeInsets.fromLTRB(16, 8, 24, 8),
    left: Text(
      leftText,
      style: const TextStyle(color: AppColors.text2, fontSize: 15),
    ),
    right: copyText == null
        ? right
        : Row(
            children: [
              Expanded(child: right),
              CopyToClipboardButton(copyText, color: AppColors.primary),
            ],
          ),
  );
}
