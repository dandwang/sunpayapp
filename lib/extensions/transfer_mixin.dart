import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/extensions/text_style.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/models/coin.dart';
import 'package:sunpay/models/transfer.dart';
import 'package:sunpay/providers/transfer.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/constants.dart';
import 'package:sunpay/utils/sheets.dart';
import 'package:sunpay/widgets/sheets.dart';
import 'package:sunpay/widgets/views.dart';

mixin TransferMixin {
  /// Providers
  TransferAccountProvider accountProvider(String? value) => transferAccountProvider(value);
  StringValueProvider get accountIdProvider => stringValueProvider(StringValueClan.transferUser);
  StringValueProvider get accountErrorProvider => stringValueProvider(StringValueClan.transferAccountError);
  BoolValueProvider get accountLoadingProvider => boolValueProvider(BoolValueClan.transferUserLoading);
  TransferAmountProvider amountProvider(String? value) => transferAmountProvider(value);
  StringValueProvider get amountErrorProvider => stringValueProvider(StringValueClan.transferAmountError);
  SelectedSunpayCoinProvider sunpayCoinProvider(String? value) => selectedSunpayCoinProvider(coin: value);
  SelectedBakongCoinProvider bakongCoinProvider(String? value) => selectedBakongCoinProvider(value);
  StringValueProvider get feeProvider => stringValueProvider(StringValueClan.transferFees);
  InputProvider get remarkProvider => inputProvider(InputClan.remark);
  InputProvider get favoriteRemarkProvider => inputProvider(InputClan.remark);
  BoolValueProvider get isFavoriteProvider => boolValueProvider(BoolValueClan.addFavorite);
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueClan.transferLoading);

  /// Widgets
  Widget buildHeader({
    required String assetName,
    required String title
  }) => _Header(assetName: assetName, title: title);

  Widget buildAccount({
    required String title,
    String? account,
    TransferMode mode = TransferMode.sunpay,
  }) => _AccountInput(
    title: title, 
    initValue: account,
    mode: mode,
  );

  Widget buildCoinSwitcher({
    String? coin
  }) => _CoinSwitcher(initCoin: coin,);

  Widget buildAmount({
    String? amount,
    String? coin,
    TransferMode mode = TransferMode.sunpay,
  }) => _AmountInput(
    initAmount: amount, 
    initCoin: coin, 
    mode: mode,
  );

  Widget buildRemark({ bool isRequired = false, }) => _RemarkInput(isRequired: isRequired,);

  Widget buildFavorite() => _AddToFavorite();

  Widget buildSummary({ 
    TransferMode mode = TransferMode.sunpay,
    String? initAmount,
    String? initCoin,
    String? initAccount,
  }) => _Summary(
    mode: mode, 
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
          leading: Image.asset('$assetPath/$assetName'),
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
class _AccountInput extends ConsumerStatefulWidget {
  const _AccountInput({ 
    required this.title,
    this.initValue,
    this.mode = TransferMode.sunpay,
  });
  final String title;
  final String? initValue;
  final TransferMode mode;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AccountInputState();
}

class _AccountInputState extends ConsumerState<_AccountInput> with TransferMixin {
  Timer? timer;

  onAccountFetch(String accountId) {
    if (widget.mode == TransferMode.bakongBank) {
      final user = TransferUser(id: accountId, isKyced: true);
      ref.read(accountProvider(widget.initValue).notifier).setUser(user);
      return;
    }
    if (accountId.length < 9) {
      ref.invalidate(accountProvider(widget.initValue));
      return;
    }
    if (timer != null) {
      timer?.cancel();
    }
    timer = Timer(const Duration(milliseconds: 500), () async {
      if (accountId.isEmpty) {
        return;
      }
      try {
        ref.read(accountLoadingProvider.notifier).set(true);
        final user = await ref.read(checkTransferExistProvider(accountId).future);
        ref.read(accountLoadingProvider.notifier).set(false);
        ref.read(accountProvider(widget.initValue).notifier).setUser(user.copyWith(id: accountId));
      } catch (e) {
        ref.read(accountErrorProvider.notifier).set(t.transfer.notExist);
        ref.read(accountLoadingProvider.notifier).set(false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(accountProvider(widget.initValue), (_, __) {});
    final error = ref.watch(accountErrorProvider);
    final loading = ref.watch(accountLoadingProvider);
    final regExp = switch (widget.mode) {
      TransferMode.sunpay => RegExp(r'[a-zA-Z0-9]'),
      _ => RegExp(r'[0-9]'),
    };
    final maxLength = switch (widget.mode) {
      TransferMode.sunpay => null,
      _ => 24,
    };
    return TextInputView(
      title: widget.title,
      placeholder: t.transfer.pAccount, 
      readOnly: widget.initValue != null && widget.initValue!.isNotEmpty,
      errorText: error.isEmpty ? null : error,
      maxLength: maxLength,
      trailing: loading
        ? const Padding(
            padding: EdgeInsets.only(right: 15),
            child: CupertinoActivityIndicator(radius: 8,),
          )
        : null,
      onChanged: (text) {
        ref.read(accountErrorProvider.notifier).set('');
        onAccountFetch(text);
      },
      inputFormatters: [
        FilteringTextInputFormatter.allow(regExp)
      ],
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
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
        Image.asset('$assetPath/$assetName', color: color,), 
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
class _AmountInput extends ConsumerStatefulWidget {
  const _AmountInput({ 
    this.initAmount,
    this.initCoin,
    required this.mode,
  });
  final String? initAmount;
  final String? initCoin;
  final TransferMode mode;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AmountInputState();
}

class _AmountInputState extends ConsumerState<_AmountInput> with TransferMixin {
  Timer? timer;

  onCoinPick(WidgetRef ref) async {
    final transferCoins = ref.read(getTransferConfigProvider).value!;
    final coin = ref.read(sunpayCoinProvider(widget.initCoin));
    final selectedCoin = await showAppSheet<String?>(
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
      ref.read(sunpayCoinProvider(widget.initCoin).notifier).set(transferCoin);
    }
  }

  onAmountAvailable(WidgetRef ref) {
    if (timer != null) {
      timer?.cancel();
    }
    timer = Timer(const Duration(milliseconds: 500), () {
      final amount =  ref.read(amountProvider(widget.initAmount));
      if (amount == null || amount.isEmpty) {
        return;
      }
      final decimalAmount = Decimal.tryParse(amount);
      if (decimalAmount == null) {
        return;
      }
      switch (widget.mode) {
        case TransferMode.sunpay:
          final coinConfig = ref.read(sunpayCoinProvider(widget.initCoin)).value;
          if (coinConfig == null) {
            return;
          }
          if (coinConfig.transferMin != null && decimalAmount < Decimal.parse(coinConfig.transferMin!)) {
            ref.read(amountErrorProvider.notifier).set('${t.transfer.minAmount} ${coinConfig.transferMin} ${coinConfig.currencyCode}');
            return;
          }
          if (coinConfig.transferMax != null && decimalAmount > Decimal.parse(coinConfig.transferMax!)) {
            ref.read(amountErrorProvider.notifier).set('${t.transfer.maxAmount} ${coinConfig.transferMax} ${coinConfig.currencyCode}');
            return;
          }
          break;
        case TransferMode.bakongBank:
          final coin = ref.read(bakongCoinProvider(widget.initCoin)).symbol;
          final coinConfig = ref.read(getBakongTransferConfigProvider('TRANSFER_BANK')).valueOrNull;
          if (coinConfig == null) {
            return;
          }
          final index = coinConfig.indexWhere((e) => e.currencyCode == coin);
          if (index < 0) {
            return;
          }
          final config = coinConfig[index];
          if (config.transferMin != null && decimalAmount < Decimal.parse(config.transferMin!)) {
            ref.read(amountErrorProvider.notifier).set('${t.transfer.minAmount} ${config.transferMin} ${config.currencyCode}');
            return;
          }
          if (config.transferMax != null && decimalAmount > Decimal.parse(config.transferMax!)) {
            ref.read(amountErrorProvider.notifier).set('${t.transfer.maxAmount} ${config.transferMax} ${config.currencyCode}');
            return;
          }
        default:
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      amountProvider(widget.initAmount), 
      (_, __) => onAmountAvailable(ref),
    );
    final error = ref.watch(amountErrorProvider);
    String placeholder;
    switch (widget.mode) {
      case TransferMode.sunpay:
        placeholder = switch(ref.watch(sunpayCoinProvider(widget.initCoin))) {
          AsyncData(:final value) when value != null => value.transferMin == null
            ? t.transfer.pAmount
            : '${value.transferMin} ~ ${value.transferMax}',
          _ => t.transfer.pAmount,
        };
        break;
      case TransferMode.bakongBank:
        final coin = ref.watch(bakongCoinProvider(widget.initCoin)).symbol;
        final config = ref.watch(getBakongTransferConfigProvider('TRANSFER_BANK'));
        switch (config) {
          case AsyncData(:final value):
            final index = value.indexWhere((e) => e.currencyCode == coin);
            if (index >= 0) {
              placeholder = '${value[index].transferMin} ~ ${value[index].transferMax} $coin';
            } else {
              placeholder = t.transfer.pAmount;
            }
            break;
          default:
            placeholder = t.transfer.pAmount;
        }
        break;
      default:
        placeholder = t.transfer.pAmount;
    }
    final trailingWidget = switch (widget.mode) {
      TransferMode.sunpay => switch(ref.watch(sunpayCoinProvider(widget.initCoin))) {
        AsyncValue(isLoading: true) => const Padding(
          padding: EdgeInsets.only(right: 10),
          child: CupertinoActivityIndicator(radius: 8,),
        ),
        AsyncData(:final value) when value != null => _CoinPickButton(
          coin: value, 
          onPressed: () => onCoinPick(ref),
        ),
        _ => IconButton(
          onPressed: () {
            ref.invalidate(sunpayCoinProvider(widget.initCoin));
          }, 
          icon: const Icon(Icons.refresh, color: AppColors.grey8F,),
        )
      },
      _ => null,
    };
    return TextInputView(
      title: t.transfer.amount,
      placeholder: placeholder,
      readOnly: widget.initAmount != null && widget.initAmount!.isNotEmpty,
      errorText: error.isEmpty ? null : error,
      trailing: trailingWidget,
      onChanged: (text) {
        ref.read(amountErrorProvider.notifier).set('');
        ref.read(amountProvider(widget.initAmount).notifier).set(text);
      },
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}

/// Remark
class _RemarkInput extends ConsumerWidget with TransferMixin {
  _RemarkInput({ required this.isRequired, });
  final bool isRequired;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(remarkProvider, (_, __) {});
    return TextInputView(
      title: t.transfer.remark,
      placeholder: isRequired ? t.transfer.pRequiredRemark : t.transfer.pRemark, 
      maxLength: isRequired ? 255 : 50,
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
    required this.mode,
    this.initAccount,
    this.initAmount,
    this.initCoin,
  });
  final TransferMode mode;
  final String? initAccount;
  final String? initAmount;
  final String? initCoin;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SummaryState();
}

class _SummaryState extends ConsumerState<_Summary> with TransferMixin {
  fetchFees() async {
    final amount = ref.read(amountProvider(widget.initAmount));
    if (amount == null || amount.isEmpty) {
      ref.invalidate(feeProvider);
      return;
    }
    if (Decimal.tryParse(amount) == null) {
      ref.invalidate(feeProvider);
      return;
    }
    TransferCoin? coin;
    switch (widget.mode) {
      case TransferMode.sunpay:
        coin = ref.read(sunpayCoinProvider(widget.initCoin)).valueOrNull;
        if (coin == null) {
          return;
        }
        final fees = coin.fees(1, amount) ?? '';
        ref.read(feeProvider.notifier).set(fees);
        break;
      case TransferMode.bakongBank:
        final bkCoin = ref.read(bakongCoinProvider(widget.initCoin)).symbol;
        final config = ref.read(getBakongTransferConfigProvider('TRANSFER_BANK')).valueOrNull;
        if (config != null) {
          final index = config.indexWhere((e) => e.currencyCode == bkCoin);
          if (index >= 0) {
            coin = config[index];
          }
        }
        if (coin == null) {
          return;
        }
        final fees = coin.fees(2, amount) ?? '';
        ref.read(feeProvider.notifier).set(fees);
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    ref.listen(accountProvider(widget.initAccount), (_, __) {
      ref.read(accountErrorProvider.notifier).set('');
      fetchFees();
    });
    if (widget.mode == TransferMode.sunpay) {
      ref.listen(sunpayCoinProvider(widget.initCoin), (_, __) => fetchFees());
    } else {
      ref.listen(bakongCoinProvider(widget.initCoin), (_, __) => fetchFees());
    }

    String? currency;
    if (widget.mode == TransferMode.sunpay) {
      currency = ref.watch(sunpayCoinProvider(widget.initCoin)).value?.currencyCode;
    } else {
      currency = ref.watch(bakongCoinProvider(widget.initCoin)).symbol;
    }
    ref.listen(amountProvider(widget.initAmount), (_, __) => fetchFees());
    final fees = ref.watch(feeProvider);
    final amount = ref.watch(amountProvider(widget.initAmount));
    
    final amountText = amount != null
      ? '$amount $currency'
      : '--';
    final feesText = fees.isNotEmpty
      ? '$fees $currency'
      : '--';
    var billAmountText = '--';
    if (amount != null && amount.isNotEmpty && fees.isNotEmpty) {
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
      'USD' => '$assetPath/coin_usd.png',
      'KHR' => '$assetPath/coin_khr.png',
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