import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import '../common/extensions/iterable.dart';
import '../extensions/date_time.dart';
import '../i18n/strings.g.dart';
import '../models/assets.dart';
import '../models/bill.dart';
import '../models/thunes/client.dart';
import '../models/thunes/fields.dart';
import '../models/thunes/triple.dart';
import '../pages/pin_code_verify.dart';
import '../providers/apis.dart';
import '../providers/batch_transfer.dart';
import '../providers/paginations.dart';
import '../providers/thunes.dart';
import '../utils/coins.dart';
import '../utils/colors.dart';
import '../utils/dialogs.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../utils/sheets.dart';
import 'buttons.dart';
import 'images.dart';
import 'sheets.dart';
import 'text.dart';
import 'user.dart';
import 'wrappers.dart';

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

class DailyBillsTile extends ConsumerWidget {
  final DailyBills dailyBills;

  const DailyBillsTile(this.dailyBills, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          alignment: Alignment.centerLeft,
          child: Text(dailyBills.dateDescription),
        ),
        BoxWrapper(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: _tiles(ref)),
        ),
      ],
    );
  }

  List<Widget> _tiles(WidgetRef ref) => List.generate(
    dailyBills.bills.length,
    (i) => _tile(ref, dailyBills.bills[i]),
  ).joinAny(const AppDivider()).toList();

  Widget _tile(WidgetRef ref, Bill bill) {
    final amountColor = bill.amountColor;
    final amountPrefix = bill.amountPrefix;
    final symbolLetter = getSymbolLetter(bill.symbol);

    Widget title = Text(bill.title);
    if (bill.bizType.id == BizType.exchangeSub) {
      title = Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          title,
          Flexible(
            child: AppText(
              '$symbolLetter${bill.amount}',
              color: AppColors.text,
              size: AppFontSize.large,
              weight: AppFontWeight.semiBold,
            ),
          ),
        ],
      );
    }

    Widget subtitle = Text(bill.translatedStatus(ref.context.t));
    if (bill.bizType.id == BizType.exchangeSub) {
      subtitle = Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          subtitle,
          Flexible(
            child: AppText(
              '-${getSymbolLetter(bill.outSymbol!)}${bill.outAmount}',
              color: const Color(0xFFFF4E53),
              size: AppFontSize.large,
              weight: AppFontWeight.semiBold,
            ),
          ),
        ],
      );
    }

    Widget? trailing;
    if (bill.bizType.id != BizType.exchangeSub) {
      trailing = AppText(
        '$amountPrefix$symbolLetter${bill.amount}',
        color: amountColor,
        size: AppFontSize.large,
        weight: AppFontWeight.semiBold,
      );
    }
    return ListTile(
      leading: bill.titleImage(),
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      onTap: () async {
        if (bill.subType == BizType.batchTransfer) {
          try {
            showLoading();
            final detail = await ref.read(
              getBatchTransferDetailProvider(bill.orderId).future,
            );
            if (!ref.context.mounted) return;
            bill = detail.billData!;
          } catch (e) {
            return showErrorToast(e);
          } finally {
            hideLoading();
          }
        }
        showAppSheet(
          ref.context,
          isScrollControlled: false,
          builder: (_) => BillDetailSheet(bill: bill),
        );
      },
    );
  }
}

class AssetTile extends ConsumerWidget {
  final _showBalanceNotifier = ValueNotifier(false);
  final BillAsset asset;

  AssetTile(this.asset, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () async {
        final pinCode = await showPinCodeVerify(ref, isViewMode: true);
        if (pinCode == null) return;
        if (!context.mounted) return;
        context.pushNamed(AppRoute.coinedBillList.name, extra: asset);
      },
      child: ValueListenableBuilder(
        valueListenable: _showBalanceNotifier,
        builder: (_, showBalance, _) {
          return BoxWrapper(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ListTile(
                        leading: UriImage(asset.icon, size: 36),
                        title: Text(asset.symbol),
                      ),
                    ),
                    if (showBalance && asset.hasFrozenAmount) ...[
                      Text(
                        '${asset.frozenAmount} ${asset.symbol} ${t.finance.asset.unavailable}',
                        style: const TextStyle(color: AppColors.greyBB),
                      ),
                      IconButton(
                        onPressed: () {
                          showFreezeDialog(context);
                        },
                        icon: const Icon(
                          Icons.help_outline,
                          color: AppColors.grey77,
                        ),
                      ),
                    ],
                  ],
                ),
                ListTile(
                  title: Text.rich(
                    TextSpan(
                      text: '${t.finance.balance}: ',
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
                    onPressed: () async {
                      if (!showBalance) {
                        final pinCode = await showPinCodeVerify(
                          ref,
                          isViewMode: true,
                        );
                        if (pinCode == null) {
                          return;
                        }
                      }
                      _showBalanceNotifier.value = !showBalance;
                    },
                    icon: SvgPicture.asset(
                      showBalance
                          ? 'assets/eye_opened.svg'
                          : 'assets/eye_closed.svg',
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ThunesContactTile extends ConsumerWidget {
  final ThunesContact contact;

  const ThunesContactTile(this.contact, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BoxWrapper(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: InkWell(
        onTap: () {
          // autofill beneficiary and credit fields
          final beneficiary = ThunesBeneficiary.fromString(
            contact.receiverInfo,
          );
          final credit = ThunesCredit.fromString(contact.creditInfo);
          ref.read(thunesUtilsProvider.notifier)
            ..setAllFields(ThunesFieldType.beneficiary, beneficiary.toJson())
            ..setAllFields(ThunesFieldType.credit, credit.toJson());
          // set selected contact
          ref.read(thunesSelectedContactProvider.notifier).set(contact);
          Navigator.of(context).pop();
        },
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const OvalAvatar(width: 40, height: 40),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(contact.beneficiaryFullName),
                      Text(contact.creditAccount),
                    ],
                  ),
                ),
                Row(
                  spacing: 8,
                  children: [
                    InkWell(
                      onTap: () async {
                        final confirmed = await showAppDialog(
                          titleText: t.common.tips,
                          contentText: t.common.confirmToDelete,
                        );
                        if (confirmed ?? false) {
                          try {
                            showLoading();
                            await ref.read(
                              apiThunesDeletePayeeProvider(
                                id: contact.id!,
                              ).future,
                            );
                            ref.invalidate(thunesContactPaginationProvider);
                          } catch (e) {
                            showErrorToast(e);
                          } finally {
                            hideLoading();
                          }
                        }
                      },
                      child: Image.asset('assets/thunes_trash.png'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ThunesOrderTile extends ConsumerWidget {
  final ThunesOrder order;

  const ThunesOrderTile(this.order, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BoxWrapper(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: InkWell(
        onTap: () {
          showAppSheet(context, builder: (_) => BillDetailSheet(bill: order));
        },
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset('assets/thunes_order.png'),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.countryCurrency,
                        style: const TextStyle(fontSize: 15),
                      ),
                      Row(
                        spacing: 8,
                        children: [
                          Expanded(child: Text(order.withdrawWayName)),
                          Expanded(
                            child: Text(
                              order.beneficiary.fullName,
                              style: const TextStyle(color: AppColors.grey77),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Text(
                  '${order.amountPrefix}${order.withdrawAmount}',
                  style: TextStyle(
                    color: order.amountColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const AppDottedLine(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text(
                  '${t.thunes.orderedDate}: ${order.createdDate.ymdhm}',
                  style: const TextStyle(color: AppColors.greyBB),
                )),
                Text(
                  order.localizedStatusText,
                  style: TextStyle(color: order.statusColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LeftRightTile extends StatelessWidget {
  final Widget left;
  final Widget? right;
  final bool? dense;
  final EdgeInsets? padding;
  final double spacing;
  final VoidCallback? onTap;

  const LeftRightTile({
    super.key,
    required this.left,
    this.right,
    this.dense,
    this.padding,
    this.spacing = 8,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding:
          padding ??
          ((dense ?? false)
              ? const EdgeInsets.fromLTRB(16, 8, 24, 8)
              : const EdgeInsets.fromLTRB(16, 16, 24, 16)),
      child: Row(
        children: [
          left,
          if (right != null) ...[
            SizedBox(width: spacing),
            Expanded(child: right!),
          ],
        ],
      ),
    );
    return onTap != null ? InkWell(onTap: onTap, child: content) : content;
  }
}

class DetailTile extends StatelessWidget {
  final String left;
  final String right;
  final String? copy;
  final bool? dense;

  const DetailTile(this.left, this.right, {super.key, this.copy, this.dense});

  @override
  Widget build(BuildContext context) {
    final rightText = Text(
      right,
      style: const TextStyle(
        color: Color(0xFF050505),
        fontWeight: FontWeight.w500,
      ),
      textAlign: TextAlign.end,
    );
    return LeftRightTile(
      dense: dense,
      left: Text(
        left,
        style: const TextStyle(
          color: AppColors.grey77,
          fontWeight: FontWeight.w500,
        ),
      ),
      right: (copy != null)
          ? Row(
              children: [
                Expanded(child: rightText),
                CopyToClipboardButton(copy!, color: AppColors.primary),
              ],
            )
          : rightText,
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
  final double? horizontalTitleGap;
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
    this.horizontalTitleGap,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasTrailingText = trailingText?.isNotEmpty ?? false;
    final hasTrailingDetail = hasDetail ?? false;
    return ListTile(
      horizontalTitleGap: horizontalTitleGap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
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
                      AppText(trailingText!, size: AppFontSize.mediumSmall, color: AppColors.greyBB),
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
    return const DottedLine(dashColor: AppColors.greyBB);
  }
}

class TileTrailingArrow extends StatelessWidget {
  const TileTrailingArrow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Icon(Icons.keyboard_arrow_right, color: AppColors.greyA3);
  }
}
