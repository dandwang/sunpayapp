import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/models/coin.dart';
import 'package:sunpay/providers/apis.dart';
import 'package:sunpay/providers/exchange.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/utils/sheets.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/sheets.dart';
import 'package:sunpay/widgets/views.dart';

class ExchangePage extends StatelessWidget {
  const ExchangePage({ super.key });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('兑汇'),
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Column(
          children: [
            _SelectInCoin(),
            const SizedBox(height: 20,),
            _SelectOutCoin(),
            const SizedBox(height: 20,),
            _AmountInput(),
            const SizedBox(height: 30,),
            _Summary(),
            const Spacer(),
            _SubmitButton(),
            const SizedBox(height: 24,),
          ],
        ),
      )
    );
  }
}

class _SelectInCoin extends ConsumerWidget with _Providers {

  onCoinPick(WidgetRef ref) async {
    final selectedCoin = ref.read(exchangeInCoinProvider);
    final coin = await showSheet<Coin>(
      ref.context, 
      builder: (_) {
        return SelectCoinSheet(
          coins: [Coin.usd, Coin.khr],
          initialSelectedCoin: selectedCoin,
        );
      },
    );
    if (coin != null && coin != selectedCoin) {
      ref.read(exchangeInCoinProvider.notifier).set(coin);
      ref.invalidate(exchangeOutCoinProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(exchangeInCoinProvider);
    return SelectorView(
      title: '购入币种',
      leading: coin != null
        ? SizedBox(height: 25, child: Image.asset(coin.icon!),)
        : null,
      value: coin?.symbol,
      placeholder: t.common.select,
      onTap: () => onCoinPick(ref),
    );
  }
}

class _SelectOutCoin extends ConsumerWidget with _Providers {
  onCoinPick(WidgetRef ref) async {
    final excludeCoin = ref.read(exchangeInCoinProvider);
    final coins = switch (excludeCoin?.symbol) {
      'USD' => [Coin.khr],
      'KHR' => [Coin.usd],
      _ => [Coin.khr, Coin.usd]
    };
    final coin = await showSheet<Coin>(
      ref.context, 
      builder: (_) {
        return SelectCoinSheet(
          coins: coins,
        );
      },
    );
    if (coin != null) {
      ref.read(exchangeOutCoinProvider.notifier).set(coin);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(exchangeOutCoinProvider);
    final balance = switch (coin) {
      null => null,
      _ => ref.watch(apiGetBalanceProvider(coin.symbol))
    };
    final balanceView = switch (balance) {
      null => null,
      AsyncValue(isLoading: true) => const CupertinoActivityIndicator(radius: 8,),
      AsyncData(:final value) => Text(
        '余额: $value ${coin!.symbol}',
        style: const TextStyle(color: AppColors.grey8F),
      ),
      AsyncValue() => IconButton(
        onPressed: () {
          ref.invalidate(apiGetBalanceProvider);
        }, 
        icon: const Icon(Icons.refresh, size: 18,),
      ),
    };
    return Stack(
      alignment: Alignment.topRight,
      children: [
        SelectorView(
          title: '付款币种',
          leading: coin != null
            ? SizedBox(height: 25, child: Image.asset(coin.icon!),)
            : null,
          value: coin?.symbol,
          placeholder: t.common.select,
          onTap: () => onCoinPick(ref),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 15),
          child: balanceView,
        )
      ],
    );
  }
}

class _AmountInput extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(amountProvider, (_, __) {});
    return TextInputView(
      title: '购入金额',
      placeholder: '输入金额', 
      onChanged: (text) {
        ref.read(amountProvider.notifier).set(text);
      },
    );
  }
}

/// Summary
class _Summary extends ConsumerWidget {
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
        const _SummaryTile(
          isPrimary: false, 
          title: '汇率: ', 
          subtitle: '--',
        ),
        const _SummaryTile(
          isPrimary: false, 
          title: 'Fee: ', 
          subtitle: '--',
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

/// Submit Button
class _SubmitButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StateButton(
      label: 'Confirm', 
      state: ButtonState.enabled,
      onPressed: () {
        context.pushNamed(AppRoute.exchangeConfirm.name);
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
  InputProvider get amountProvider => inputProvider(InputFamilies.rechargePhoneNumber);
}