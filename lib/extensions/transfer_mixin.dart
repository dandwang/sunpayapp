import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/models/coin.dart';
import 'package:sunpay/providers/transfer.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/sheets.dart';
import 'package:sunpay/widgets/sheets.dart';
import 'package:sunpay/widgets/views.dart';

mixin TransferMixin {
  /// Providers
  TransferAccountProvider accountProvider(String? value) => transferAccountProvider(value);
  TransferAmountProvider amountProvider(String? value) => transferAmountProvider(value);
  TransferCoinProvider coinProvider(String? value) => transferCoinProvider(value);
  InputProvider get remarkProvider => inputProvider(InputFamilies.remark);
  InputProvider get favoriteRemarkProvider => inputProvider(InputFamilies.remark);
  BoolValueProvider get isFavoriteProvider => boolValueProvider(BoolValueFamilies.addFavorite);

  /// Widgets
  Widget buildHeader({
    required String assetName,
    required String title
  }) => _Header(assetName: assetName, title: title);

  Widget buildAccount({
    required String title,
    String? account
  }) => _AccountInput(title: title, initValue: account,);

  Widget buildCoinSwitcher({
    String? coin
  }) => _CoinSwitcher(initCoin: coin,);

  Widget buildAmount({
    String? amount,
    String? coin,
    bool showCoinPicker = false,
  }) => _AmountInput(initAmount: amount, initCoin: coin, showCoinPicker: showCoinPicker,);

  Widget buildRemark() => _RemarkInput();

  Widget buildFavorite() => _AddToFavorite();

  Widget buildSummary({ bool hasFee = true }) => _Summary(hasFee: hasFee);
}

/// Header
class _Header extends StatelessWidget {
  const _Header({
    required this.assetName,
    required this.title
  });
  final String assetName;
  final String title;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Image.asset('assets/$assetName'),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 16, 
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const Divider(
          indent: 15,
          endIndent: 15,
          color: AppColors.greyEE,
          thickness: 0.5,
        )
      ],
    );
  }
}

/// Account
class _AccountInput extends ConsumerWidget with TransferMixin {
  const _AccountInput({ 
    required this.title,
    this.initValue,
  });
  final String title;
  final String? initValue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(accountProvider(initValue), (_, __) {});
    return TextInputView(
      title: title,
      placeholder: 'Enter', 
      readOnly: initValue != null && initValue!.isNotEmpty,
      initialValue: ref.read(accountProvider(initValue))?.name,
      onChanged: (text) {
        ref.read(accountProvider(initValue).notifier).set(text);
      }
    );
  }
}

/// Coin switcher
class _CoinSwitcher extends ConsumerWidget with TransferMixin {
  const _CoinSwitcher({ this.initCoin });
  final String? initCoin;

  Widget coinTile(WidgetRef ref, {
    required bool isUsd,
    required bool selected
  }) {
    final color = selected ? Colors.white : AppColors.grey8F;
    final textStyle = TextStyle(fontSize: 12, color: color);
    final assetName = isUsd ? 'transfer_usd.png' : 'transfer_khr.png';
    final coinName = isUsd ? 'US Dollar' : 'Khmer Reil';
    Widget child = Row(
      spacing: 5,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: double.infinity,),
        Image.asset('assets/$assetName', color: color,), 
        Text(coinName, style: textStyle,)
      ],
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        final coin = isUsd ? Coin.usd : Coin.khr;
        ref.read(coinProvider(initCoin).notifier).set(coin);
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(coinProvider(initCoin));
    final switchThumbnail = AnimatedAlign(
      alignment: Alignment(coin.symbol == 'USD' ? -1 : 1, 0), 
      duration: const Duration(milliseconds: 200),
      child: FractionallySizedBox(
        widthFactor: 0.5,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(4)
          ),
        ),
      ),
    );
    final coinsView = Row(
      children: [
        Expanded(child: coinTile(ref, isUsd: true, selected: coin.symbol == 'USD',),),
        Expanded(child: coinTile(ref, isUsd: false, selected: coin.symbol == 'KHR',),),
      ],
    );
    Widget child = Container(
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 15),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.greyF5,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Stack(
        children: [
          switchThumbnail,
          coinsView
        ],
      )
    );

    return Column(
      spacing: 5,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 15),
          child: Text(
            'Choose Transfer Currency',
            style: TextStyle(fontSize: 14, color: AppColors.text),
          ),
        ),
        child,
      ],
    );
  }
}

/// Amount with Coin
class _AmountInput extends ConsumerWidget with TransferMixin {
  const _AmountInput({ 
    this.initAmount,
    this.initCoin,
    this.showCoinPicker = false,
  });
  final String? initAmount;
  final String? initCoin;
  final bool showCoinPicker;

  onCoinPick(WidgetRef ref) async {
    showSheet(
      ref.context, 
      builder: (_) => SelectCoinSheet(coins: [Coin.usd, Coin.khr])
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(amountProvider(initAmount), (_, __) {});
    final coin = ref.watch(coinProvider(initCoin));
    return TextInputView(
      title: '金额',
      placeholder: 'Enter', 
      readOnly: initAmount != null && initAmount!.isNotEmpty,
      initialValue: ref.read(amountProvider(initAmount)),
      trailing: showCoinPicker 
        ? _CoinPickButton(
            coin: coin, 
            onPressed: () => onCoinPick(ref)
          )
        : null,
      onChanged: (text) {
        ref.read(amountProvider(initAmount).notifier).set(text);
      }
    );
  }
}

/// Remark
class _RemarkInput extends ConsumerWidget with TransferMixin {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(remarkProvider, (_, __) {});
    return TextInputView(
      title: '备注',
      placeholder: 'Optional (2~50 chars)', 
      onChanged: (text) {
        ref.read(remarkProvider.notifier).set(text);
      }
    );
  }
}

/// Favorite
class _AddToFavorite extends ConsumerWidget with TransferMixin {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    final added = ref.watch(isFavoriteProvider);
    if (added) {
      ref.listen(favoriteRemarkProvider, (_, __) {});
    }
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (added)
            Expanded(
              child: TextInputView(
                margin: const EdgeInsets.only(right: 15),
                placeholder: 'Enter name', 
                ignoreError: true,
                onChanged: (text) {},
              ),
            )
          else
            Text('Add to Favorites', style: textStyle,),
          CupertinoSwitch(
            value: added, 
            onChanged: (_) {
              ref.read(isFavoriteProvider.notifier).set(!added);
            }
          ),
        ],
      ),
    );
  }
}

/// Summary
class _Summary extends ConsumerWidget {
  const _Summary({ required this.hasFee });
  final bool hasFee;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    Widget child = Column(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('摘要', style: textTheme.bodyLarge,),
        const _SummaryTile(
          isPrimary: false, 
          title: 'Amount to Receive:', 
          subtitle: '--'
        ),
        const _SummaryTile(
          isPrimary: false, 
          title: 'Transfer Amount:', 
          subtitle: '--'
        ),
        if (hasFee)
          const _SummaryTile(
            isPrimary: false, 
            title: 'Fee: ', 
            subtitle: '--'
          ),
        const _SummaryTile(
          isPrimary: true, 
          title: 'Debit Amount:', 
          subtitle: '--'
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: child,
    );
  }
}

class _CoinPickButton extends StatelessWidget {
  const _CoinPickButton({
    required this.coin,
    required this.onPressed
  });
  final Coin coin;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: const EdgeInsets.only(right: 5),
      onPressed: onPressed,
      child: Row(
        children: [
          Image.asset(coin.icon!, height: 25),
          const SizedBox(width: 5),
          Text(
            coin.symbol,
            style: const TextStyle(color: AppColors.grey8F, fontSize: 14),
          ),
          const Icon(Icons.arrow_drop_down, color: AppColors.greyBB),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({ 
    required this.isPrimary,
    required this.title,
    required this.subtitle,
  });
  final bool isPrimary;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    var textStyle = isPrimary 
      ? Theme.of(context).textTheme.bodyMedium
      : Theme.of(context).textTheme.bodySmall;
    textStyle = textStyle?.copyWith(
      color: isPrimary ? AppColors.primary : AppColors.grey8F,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: textStyle,),
        Text(subtitle, style: textStyle,),
      ],
    );
  }
}