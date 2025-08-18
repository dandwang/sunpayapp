import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../extensions/text_style.dart';
import '../i18n/strings.g.dart';
import '../models/exchange.dart';
import '../providers/apis.dart';
import '../providers/exchange.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/routes.dart';
import '../utils/sheets.dart';
import '../widgets/buttons.dart';
import '../widgets/sheets.dart';
import '../widgets/views.dart';

class ExchangePage extends ConsumerWidget {
  const ExchangePage({ super.key });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coinPairs = ref.watch(getExchangeCoinsProvider);
    final child = switch (coinPairs) {
      AsyncValue(isLoading: true) => const Center(
        child: CupertinoActivityIndicator(),
      ),
      AsyncData(:final value) => Column(
        children: [
          _SelectInCoin(value),
          const SizedBox(height: 20),
          _SelectOutCoin(value),
          const SizedBox(height: 20),
          _AmountInput(value),
          const SizedBox(height: 30),
          _Summary(value),
          const Spacer(),
          _SubmitButton(value),
          const SizedBox(height: 24),
        ],
      ),
      AsyncValue(:final error) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$error', style: const TextStyle().small().grey8F(),),
            FilledButton.icon(
              onPressed: () {
                ref.invalidate(getExchangeCoinsProvider);
              }, 
              label: Text(t.common.reload),
              icon: const Icon(Icons.refresh),
            )
          ],
        ),
      )
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(t.exchange.self),
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: child
      )
    );
  }
}

class _SelectInCoin extends ConsumerWidget with _Providers {
  _SelectInCoin(this.coins);
  final List<ExchangeCoinPair> coins;

  onCoinPick(WidgetRef ref) async {
    final selectedCoin = ref.read(exchangeInCoinProvider);
    final coins = ref.read(getExchangeCoinsProvider).value!;
    final coin = await showAppSheet<String>(
      ref.context, 
      builder: (_) {
        return ListTileSheet(
          title: t.exchange.selectCoin,
          items: coins.map((e) => e.to.currency).toSet().toList(),
          selectedItem: selectedCoin?.currency,
        );
      },
    );
    if (coin != null && coin != selectedCoin?.currency) {
      final coinPair = coins.firstWhere((e) => e.to.currency == coin);
      ref.read(exchangeInCoinProvider.notifier).set(coinPair.to);
      ref.invalidate(exchangeOutCoinProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(exchangeInCoinProvider);
    final assetName = switch (coin?.currency) {
      'USD' => 'assets/coin_usd.png',
      'KHR' => 'assets/coin_khr.png',
      _ => null,
    };
    return SelectorView(
      title: t.exchange.toCoin,
      leading: assetName != null
        ? SizedBox(height: 25, child: Image.asset(assetName),)
        : null,
      value: coin?.currency,
      placeholder: t.common.select,
      onTap: () => onCoinPick(ref),
    );
  }
}

class _SelectOutCoin extends ConsumerWidget with _Providers {
  _SelectOutCoin(this.coins);
  final List<ExchangeCoinPair> coins;

  onCoinPick(WidgetRef ref) async {
    final selectedCoin = ref.read(exchangeOutCoinProvider);
    var coins = ref.read(getExchangeCoinsProvider).value!;
    final inCoin = ref.read(exchangeInCoinProvider);
    if (inCoin != null) {
      coins = coins.where((e) => e.to.currency == inCoin.currency).toList();
    }

    final coin = await showAppSheet<String>(
      ref.context, 
      builder: (_) {
        return ListTileSheet(
          title: t.exchange.selectCoin,
          items: coins.map((e) => e.from.currency).toSet().toList(),
          selectedItem: selectedCoin?.currency,
        );
      },
    );
    if (coin != null && coin != selectedCoin?.currency) {
      final coinPair = coins.firstWhere((e) => e.from.currency == coin);
      ref.read(exchangeOutCoinProvider.notifier).set(coinPair.from);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(exchangeOutCoinProvider);
    final assetName = switch (coin?.currency) {
      'USD' => 'assets/coin_usd.png',
      'KHR' => 'assets/coin_khr.png',
      _ => null,
    };
    final balance = switch (coin) {
      null => null,
      _ => ref.watch(apiGetBalanceProvider(coin.currency))
    };
    final balanceView = switch (balance) {
      null => null,
      AsyncValue(isLoading: true) => const CupertinoActivityIndicator(radius: 8,),
      AsyncData(:final value) => Text(
        '${t.exchange.balance}: $value ${coin!.currency}',
        style: const TextStyle(color: AppColors.grey8F),
      ),
      AsyncValue() => CupertinoButton(
        padding: EdgeInsets.zero,
        sizeStyle: CupertinoButtonSize.small,
        onPressed: () {
          ref.invalidate(apiGetBalanceProvider);
        }, 
        child: const Icon(Icons.refresh, size: 18, color: AppColors.grey8F,),
      ),
    };
    return Stack(
      alignment: Alignment.topRight,
      children: [
        SelectorView(
          title: t.exchange.fromCoin,
          leading: assetName != null
            ? SizedBox(height: 25, child: Image.asset(assetName),)
            : null,
          value: coin?.currency,
          placeholder: t.common.select,
          onTap: () => onCoinPick(ref),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 15),
          child: balanceView,
        ),
      ],
    );
  }
}

class _AmountInput extends ConsumerWidget with _Providers {
  _AmountInput(this.coins);
  final List<ExchangeCoinPair> coins;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inCoin = ref.watch(exchangeInCoinProvider);
    final outCoin = ref.watch(exchangeOutCoinProvider);
    ExchangeCoinPair? coinPair;
    if (inCoin != null && outCoin != null) {
      coinPair = coins.firstWhere((e) {
        return e.from.currency == outCoin.currency &&
            e.to.currency == inCoin.currency;
        },
      );
    }
    ref.listen(amountProvider, (_, text) {
      final balance = switch (outCoin) {
        null => null,
        _ => ref.read(apiGetBalanceProvider(outCoin.currency)).valueOrNull
      };
      if (coinPair == null || balance == null || text.isEmpty) {
        ref.read(errorProvider.notifier).set('');
        return;
      }
      final balanceAmount = Decimal.parse(balance);
      final convertedAmount = Decimal.parse(coinPair.outAmountBase(Decimal.parse(text)));
      final range = coinPair.limitAmount();
      final min = Decimal.parse(range[0]);
      final max = Decimal.parse(range[1]);
      if (convertedAmount > balanceAmount) {
        ref.read(errorProvider.notifier).set(t.exchange.lessBalance);
      } else if (Decimal.parse(text) < min) {
        ref.read(errorProvider.notifier).set('${t.exchange.limitAmount}: ${range[0]} ~ ${range[1]} ${inCoin?.currency}');
      } else if (Decimal.parse(text) > max) {
        ref.read(errorProvider.notifier).set('${t.exchange.limitAmount}: ${range[0]} ~ ${range[1]} ${inCoin?.currency}');
      } else {   
        ref.read(errorProvider.notifier).set(''); 
      }
      // final toBalance = coinPair.inAmountBase(Decimal.parse(balance));
      // final range = coinPair.limitAmount();
      // final min = Decimal.parse(range[0]);
      // final max = Decimal.parse(range[1]);
      // final real = Decimal.parse(text); 
      // debugPrint('------->$balance $toBalance $min $max $real');
      // if (real > Decimal.parse(toBalance)) {
      //   ref.read(errorProvider.notifier).set(t.exchange.lessBalance);
      // } else if (real < min) {
      //   ref.read(errorProvider.notifier).set('${t.exchange.limitAmount}: ${range[0]} ~ ${range[1]} ${inCoin?.currency}');
      // } else if (real > max) {
      //   ref.read(errorProvider.notifier).set('${t.exchange.limitAmount}: ${range[0]} ~ ${range[1]} ${inCoin?.currency}');
      // } else {
      //   ref.read(errorProvider.notifier).set('');
      // }
    });

    final error = ref.watch(errorProvider);
    final range = coinPair?.limitAmount();
    return TextInputView(
      title: t.exchange.receivedAmount,
      errorText: error.isEmpty ? null : error,
      placeholder: coinPair != null
        ? '${range![0]} ~ ${range[1]}'
        : t.exchange.pAmount,
      trailing: inCoin != null
        ? Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Text(inCoin.currency),
          )
        : null,
      onChanged: (text) {
        ref.read(amountProvider.notifier).set(text);
      },
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]+'))
      ],
    );
  }
}

/// Summary
class _Summary extends ConsumerWidget with _Providers {
  const _Summary(this.coins);
  final List<ExchangeCoinPair> coins;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final inCoin = ref.watch(exchangeInCoinProvider);
    final outCoin = ref.watch(exchangeOutCoinProvider);
    final amount = ref.watch(amountProvider);
    final decimalAmount = Decimal.tryParse(amount);

    ExchangeCoinPair? coinPair;
    if (inCoin != null && outCoin != null) {
      coinPair = coins.firstWhere(
        (e) => e.from.currency == outCoin.currency && e.to.currency == inCoin.currency,
      );
    }

    final receiveAmount = decimalAmount != null && inCoin != null
      ? '$amount ${inCoin.currency}'
      : '--';
    
    final lossAmount = decimalAmount != null && outCoin != null && coinPair != null
      ? '${coinPair.outAmountBase(decimalAmount)} ${outCoin.currency}'
      : '--';

    Widget child = Column(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.common.summary, style: textTheme.bodyLarge,),
        _SummaryTile(
          isPrimary: false, 
          title: '${t.exchange.receivedAmount}: ', 
          subtitle: receiveAmount
        ),
        _SummaryTile(
          isPrimary: false, 
          title: '${t.exchange.transferAmount}: ', 
          subtitle: lossAmount
        ),
        _SummaryTile(
          isPrimary: false, 
          title: '${t.exchange.rate}: ', 
          subtitle: coinPair?.exchangeRateDisplay ?? '--',
        ),
        // const _SummaryTile(
        //   isPrimary: false, 
        //   title: 'Fee: ', 
        //   subtitle: '--',
        // ),
        _SummaryTile(
          isPrimary: true, 
          title: '${t.exchange.debitAmount}: ', 
          subtitle: lossAmount
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: child,
    );
  }
}

/// Submit Button
class _SubmitButton extends ConsumerWidget with _Providers {
  _SubmitButton(this.coins);
  final List<ExchangeCoinPair> coins;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inCoin = ref.watch(exchangeInCoinProvider);
    final outCoin = ref.watch(exchangeOutCoinProvider);
    final amount = ref.watch(amountProvider);
    final decimalAmount = Decimal.tryParse(amount);

    var state = ButtonState.disabled;
    final balance = switch (outCoin) {
      null => null,
      _ => ref.watch(apiGetBalanceProvider(outCoin.currency))
    };

    if (inCoin != null && outCoin != null && decimalAmount != null) {
      final coinPair = coins.firstWhere(
        (e) => e.from.currency == outCoin.currency && e.to.currency == inCoin.currency,
      );
      final balanceAmount = switch (balance) {
        AsyncData(:final value) => value,
        _ => null,
      };
      if (balanceAmount != null) {
        final convertedBalance = Decimal.parse(balanceAmount);
        final convertedAmount = Decimal.parse(coinPair.outAmountBase(decimalAmount));
        final range = coinPair.limitAmount();
        final min = Decimal.parse(range[0]);
        final max = Decimal.parse(range[1]);
        if (convertedAmount > convertedBalance) {
        } else if (decimalAmount < min) {
        } else if (decimalAmount > max) {
        } else {   
          state = ButtonState.enabled; 
        }
        // final toBalance = coinPair.inAmountBase(Decimal.parse(balanceAmount));
        // final min = coinPair.inAmountBase(coinPair.range[0]);
        // final max = coinPair.inAmountBase(coinPair.range[1]);
        // if (decimalAmount > Decimal.parse(toBalance)) {
        // } else if (decimalAmount < Decimal.parse(min)) {
        // } else if (decimalAmount > Decimal.parse(max)) {
        // } else {
        //   state = ButtonState.enabled;
        // }
      }
    }

    return StateButton(
      label: t.common.confirm, 
      state: state,
      onPressed: () {
        final coinPair = coins.firstWhere(
          (e) => e.from.currency == outCoin!.currency && e.to.currency == inCoin!.currency,
        );
        final data = ExchangePreview(
          inCoin: inCoin!.currency, 
          inAmount: amount, 
          outCoin: outCoin!.currency, 
          outAmount: coinPair.outAmountBase(decimalAmount!).toString(),
          rate: coinPair.baseCoin == coinPair.from.currency
            ? coinPair.rawData['outRate']
            : coinPair.rawData['inRate'],
          displayRate: coinPair.rate.truncate(scale: 4).toString(),
          bizNo: coinPair.uid!
        );
        context.pushNamed(
          AppRoute.exchangeConfirm.name,
          extra: data
        );
      },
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

mixin _Providers {
  InputProvider get amountProvider => inputProvider(InputClan.rechargePhoneNumber);
  StringValueProvider get errorProvider => stringValueProvider(StringValueClan.exchangeError);
}