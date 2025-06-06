import 'dart:async';
import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/extensions/text_style.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/models/coin.dart';
import 'package:sunpay/models/transfer.dart';
import 'package:sunpay/providers/transfer.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/sheets.dart';
import 'package:sunpay/widgets/sheets.dart';
import 'package:sunpay/widgets/views.dart';

mixin TransferMixin {
  /// Providers
  TransferAccountProvider accountProvider(String? value) => transferAccountProvider(value);
  StringValueProvider get accountErrorProvider => stringValueProvider(StringValueClan.transferAccountError);
  TransferAmountProvider amountProvider(String? value) => transferAmountProvider(value);
  SelectedSunpayCoinProvider sunpayCoinProvider(String? value) => selectedSunpayCoinProvider(coin: value);
  SelectedBakongCoinProvider bakongCoinProvider(String? value) => selectedBakongCoinProvider(value);
  StringValueProvider get feeProvider => stringValueProvider(StringValueClan.transferFees);
  InputProvider get remarkProvider => inputProvider(InputClan.remark);
  InputProvider get favoriteRemarkProvider => inputProvider(InputClan.remark);
  BoolValueProvider get isFavoriteProvider => boolValueProvider(BoolValueClan.addFavorite);
  BoolValueProvider get enabledSubmitButton => boolValueProvider(BoolValueClan.transferEnabled);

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

  Widget buildSummary({ 
    bool isSunpay = true,
    String? initAmount,
    String? initCoin,
    String? initAccount,
  }) => _Summary(
    isSunpay: isSunpay, 
    initAmount: initAmount, 
    initCoin: initCoin,
    initAccount: initAccount,
  );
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
    final error = ref.watch(accountErrorProvider);
    return TextInputView(
      title: title,
      placeholder: t.transfer.pAccount, 
      readOnly: initValue != null && initValue!.isNotEmpty,
      initialValue: ref.read(accountProvider(initValue))?.name,
      errorText: error.isEmpty ? null : error,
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
        ref.read(bakongCoinProvider(initCoin).notifier).set(coin);
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(bakongCoinProvider(initCoin));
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
            t.transfer.pickCoin,
            style: const TextStyle().medium(),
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
    final transferCoins = ref.read(getTransferConfigProvider).value!;
    final coin = ref.read(sunpayCoinProvider(initCoin));
    final selectedCoin = await showSheet<String?>(
      ref.context, 
      builder: (_) {
        return ListTileSheet(
          title: t.transfer.pickCoin,
          items: transferCoins.map((e) => e.currencyCode).toList(),
          selectedItem: coin.value?.currencyCode,
        );
      }
    );
    if (selectedCoin != null) {
      final transferCoin = transferCoins.firstWhere((e) => e.currencyCode == selectedCoin);
      ref.read(sunpayCoinProvider(initCoin).notifier).set(transferCoin);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(amountProvider(initAmount), (_, __) {});
    if (showCoinPicker) {
      final coin = ref.watch(sunpayCoinProvider(initCoin));
      final placeholder = switch (coin) {
        AsyncData(:final value) => value.transferMin == null
          ? t.transfer.pAmount
          : '${value.transferMin} ~ ${value.transferMax}',
        _ => t.transfer.pAmount,
      };
      final trailing = switch (coin) {
        AsyncValue(isLoading: true) => const Padding(
          padding: EdgeInsets.only(right: 10),
          child: CupertinoActivityIndicator(radius: 8,),
        ),
        AsyncData(:final value) => _CoinPickButton(
          coin: value, 
          onPressed: () => onCoinPick(ref),
        ),
        _ => IconButton(
          onPressed: () {
            ref.invalidate(sunpayCoinProvider(initCoin));
          }, 
          icon: const Icon(Icons.refresh, color: AppColors.grey8F,),
        )
      };
      return TextInputView(
        title: t.transfer.amount,
        placeholder: placeholder, 
        readOnly: initAmount != null && initAmount!.isNotEmpty,
        initialValue: ref.read(amountProvider(initAmount)),
        trailing: trailing,
        onChanged: (text) {
          ref.read(amountProvider(initAmount).notifier).set(text);
        }
      );
    }
    return TextInputView(
      title: t.transfer.amount,
      placeholder: t.transfer.pAmount,
      readOnly: initAmount != null && initAmount!.isNotEmpty,
      initialValue: ref.read(amountProvider(initAmount)),
      onChanged: (text) {
        ref.read(amountProvider(initAmount).notifier).set(text);
      },
    );
  }
}

/// Remark
class _RemarkInput extends ConsumerWidget with TransferMixin {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(remarkProvider, (_, __) {});
    return TextInputView(
      title: t.transfer.remark,
      placeholder: t.transfer.pRemark, 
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
                placeholder: t.transfer.pName, 
                ignoreError: true,
                onChanged: (text) {},
              ),
            )
          else
            Text(
              t.transfer.addToFavorite, 
              style: const TextStyle().mediumLarge(),
            ),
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
class _Summary extends ConsumerStatefulWidget {
  const _Summary({ 
    required this.isSunpay,
    this.initAccount,
    this.initAmount,
    this.initCoin,
  });
  final bool isSunpay;
  final String? initAccount;
  final String? initAmount;
  final String? initCoin;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SummaryState();
}

class _SummaryState extends ConsumerState<_Summary> with TransferMixin {
  Timer? timer;

  fetchFees() async {
    if (timer != null) {
      timer?.cancel();
    }
    final amount = ref.read(amountProvider(widget.initAmount));
    if (amount == null || amount.isEmpty) {
      ref.invalidate(feeProvider);
      ref.read(enabledSubmitButton.notifier).set(false);
      return;
    }
    if (Decimal.tryParse(amount) == null) {
      ref.invalidate(feeProvider);
      ref.read(enabledSubmitButton.notifier).set(false);
      return;
    }
    final account = ref.read(accountProvider(widget.initAccount))?.id;
    if (account == null || account.isEmpty) {
      ref.invalidate(feeProvider);
      ref.read(enabledSubmitButton.notifier).set(false);
      return;
    }
    timer = Timer(const Duration(milliseconds: 500), () async {
      final coin = ref.read(sunpayCoinProvider(widget.initCoin)).value;
      try {
        final options = {
          'symbol': coin?.currencyCode,
          'amount': amount,
          'bizType': 'TRANSFER',
          'payeeId': account
        };
        ref.read(enabledSubmitButton.notifier).set(false);
        final fees = await ref.read(transferFeeProvider(options).future);
        ref.read(feeProvider.notifier).set(fees);
        ref.read(enabledSubmitButton.notifier).set(true);
      } catch (e) {
        ref.invalidate(feeProvider);
        ref.read(enabledSubmitButton.notifier).set(false);
        if ('$e'.contains('[W1049]')) {
          ref.read(accountErrorProvider.notifier).set('帐户不存在');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    ref.listen(accountProvider(widget.initAccount), (_, __) {
      ref.read(accountErrorProvider.notifier).set('');
      fetchFees();
    });
    if (widget.isSunpay) {
      ref.listen(sunpayCoinProvider(widget.initCoin), (_, __) => fetchFees());
    }

    String? currency;
    if (widget.isSunpay) {
      currency = ref.read(sunpayCoinProvider(widget.initCoin)).value?.currencyCode;
    } else {
      currency = ref.read(bakongCoinProvider(widget.initCoin)).symbol;
    }
    ref.listen(amountProvider(widget.initAmount), (_, __) => fetchFees());
    final fees = ref.watch(feeProvider);
    final amount = ref.read(amountProvider(widget.initAmount));
    
    final amountText = fees.isNotEmpty
      ? '$amount $currency'
      : '--';
    final feesText = fees.isNotEmpty
      ? '$fees $currency'
      : '--';
    var billAmountText = '--';
    if (amount != null && fees.isNotEmpty) {
      final billAmount = Decimal.parse(amount) + Decimal.parse(fees);
      billAmountText = '$billAmount $currency';
    }

    Widget child = Column(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.common.summary, style: textTheme.bodyLarge,),
        _SummaryTile(
          isPrimary: false, 
          title: '${t.transfer.amount}: ', 
          subtitle: amountText
        ),
        _SummaryTile(
          isPrimary: false, 
          title: '${t.transfer.receivedAmount}: ', 
          subtitle: amountText
        ),
        _SummaryTile(
          isPrimary: false,
          title: '${t.transfer.fees}: ',
          subtitle: feesText,
        ),
        _SummaryTile(
          isPrimary: true, 
          title: '${t.transfer.debitAmount}:', 
          subtitle: billAmountText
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
  final TransferCoin coin;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final assetName = switch (coin.currencyCode) {
      'USD' => 'assets/coin_usd.png',
      'KHR' => 'assets/coin_khr.png',
      _ => null
    };
    return CupertinoButton(
      padding: const EdgeInsets.only(right: 5),
      onPressed: onPressed,
      child: Row(
        children: [
          if (assetName != null)
            Image.asset(assetName, height: 25),
          const SizedBox(width: 5),
          Text(
            coin.currencyCode,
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