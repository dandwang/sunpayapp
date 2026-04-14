import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../common/text_input_formatters.dart';
import '../extensions/text_style.dart';
import '../i18n/strings.g.dart';
import '../models/exchange.dart';
import '../providers/apis.dart';
import '../providers/exchange.dart';
import '../providers/inputs.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/routes.dart';
import '../utils/sheets.dart';
import '../widgets/buttons.dart';
import '../widgets/sheets.dart';
import '../widgets/views.dart';
import '/widgets/scaffolds.dart';

class ExchangePage extends ConsumerStatefulWidget {
  const ExchangePage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ExchangePageState();
}

class _ExchangePageState extends ConsumerState<ExchangePage> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final coinPairs = ref.watch(getExchangeCoinsProvider);
    final child = switch (coinPairs) {
      AsyncValue(isLoading: true) => const Center(
        child: CupertinoActivityIndicator(),
      ),
      AsyncData(:final value) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          children: [
            _ToCurrencyPickerView(value, _controller),
            const SizedBox(height: 20),
            _FromCurrencyPickerView(value, _controller),
            const SizedBox(height: 20),
            _AmountInput(value, _controller),
            const SizedBox(height: 30),
            _Summary(value),
          ],
        ),
      ),
      AsyncValue(:final error) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$error', style: const TextStyle().small().grey8F()),
            FilledButton.icon(
              onPressed: () {
                ref.invalidate(getExchangeCoinsProvider);
              },
              label: Text(t.common.reload),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      ),
    };

    final submitButton = switch (coinPairs) {
      AsyncData(:final value) => _SubmitButton(value),
      _ => const SizedBox(),
    };
    return AppScaffold(
      useInverse: true,
      appBar: ScaffoldAppBar(
        title: Text(t.exchange.self),
      ),
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: child,
      ),
      bottomNavigationBar: submitButton,
    );
  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
  }
}

/// 兑入币种选择
class _ToCurrencyPickerView extends ConsumerWidget with _Providers {
  _ToCurrencyPickerView(this.pairs, this.controller);
  final List<ExchangeCurrencyPair> pairs;
  final TextEditingController controller;

  void onCoinPick(WidgetRef ref) async {
    final selectedCoin = ref.read(exchangeToCurrencyProvider);
    final pairs = ref.read(getExchangeCoinsProvider).value!;
    final coin = await showAppSheet<String>(
      ref.context,
      builder: (_) {
        return ListTileSheet(
          title: t.exchange.selectCoin,
          items: pairs.map((e) => e.toCurrency.symbol).toSet().toList(),
          selectedItem: selectedCoin?.symbol,
        );
      },
    );
    if (coin != null && coin != selectedCoin?.symbol) {
      final coinPair = pairs.firstWhere((e) => e.toCurrency.symbol == coin);
      ref.read(exchangeToCurrencyProvider.notifier).set(coinPair.toCurrency);
      ref.invalidate(exchangeFromCurrencyProvider);
      controller.text = '';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(exchangeToCurrencyProvider);
    final assetName = switch (coin?.symbol) {
      'USD' => 'assets/coin_usd.png',
      'KHR' => 'assets/coin_khr.png',
      _ => null,
    };
    return SelectorView(
      useInverse: true,
      title: t.exchange.toCoin,
      leading: assetName != null
          ? SizedBox(height: 25, child: Image.asset(assetName))
          : null,
      value: coin?.symbol,
      placeholder: t.common.select,
      onTap: () => onCoinPick(ref),
    );
  }
}

class _FromCurrencyPickerView extends ConsumerWidget with _Providers {
  _FromCurrencyPickerView(this.pairs, this.controller);
  final List<ExchangeCurrencyPair> pairs;
  final TextEditingController controller;

  void onCoinPick(WidgetRef ref) async {
    final selectedCoin = ref.read(exchangeFromCurrencyProvider);
    var availablePairs = ref.read(getExchangeCoinsProvider).value!;
    final toCurrency = ref.read(exchangeToCurrencyProvider);
    if (toCurrency != null) {
      availablePairs = pairs
          .where((e) => e.toCurrency.symbol == toCurrency.symbol)
          .toList();
    }

    final coin = await showAppSheet<String>(
      ref.context,
      builder: (_) {
        return ListTileSheet(
          title: t.exchange.selectCoin,
          items: availablePairs
              .map((e) => e.fromCurrency.symbol)
              .toSet()
              .toList(),
          selectedItem: selectedCoin?.symbol,
        );
      },
    );
    if (coin != null && coin != selectedCoin?.symbol) {
      final coinPair = pairs.firstWhere((e) => e.fromCurrency.symbol == coin);
      ref
          .read(exchangeFromCurrencyProvider.notifier)
          .set(coinPair.fromCurrency);
      controller.text = '';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(exchangeFromCurrencyProvider);
    final assetName = switch (coin?.symbol) {
      'USD' => 'assets/coin_usd.png',
      'KHR' => 'assets/coin_khr.png',
      _ => null,
    };
    final balance = switch (coin) {
      null => null,
      _ => ref.watch(apiGetBalanceProvider(coin.symbol)),
    };
    final balanceView = switch (balance) {
      null => null,
      AsyncValue(isLoading: true) => const CupertinoActivityIndicator(
        radius: 8,
      ),
      AsyncData(:final value) => Text(
        '${t.exchange.balance}: $value ${coin!.symbol}',
        style: const TextStyle(color: AppColors.grey8F),
      ),
      AsyncValue() => CupertinoButton(
        padding: EdgeInsets.zero,
        sizeStyle: CupertinoButtonSize.small,
        onPressed: () {
          ref.invalidate(apiGetBalanceProvider);
        },
        child: const Icon(Icons.refresh, size: 18, color: AppColors.grey8F),
      ),
    };
    return SelectorView(
      useInverse: true,
      title: t.exchange.fromCoin,
      leading: assetName != null
          ? SizedBox(height: 25, child: Image.asset(assetName))
          : null,
      value: coin?.symbol,
      placeholder: t.common.select,
      subtitle: balanceView,
      onTap: () => onCoinPick(ref),
    );
  }
}

class _AmountInput extends ConsumerWidget with _Providers {
  _AmountInput(this.coins, this.controller);
  final List<ExchangeCurrencyPair> coins;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toCurrency = ref.watch(exchangeToCurrencyProvider);
    final fromCurrency = ref.watch(exchangeFromCurrencyProvider);
    ExchangeCurrencyPair? currencyPair;
    if (toCurrency != null && fromCurrency != null) {
      currencyPair = coins.firstWhere((e) {
        return e.fromCurrency.symbol == fromCurrency.symbol &&
            e.toCurrency.symbol == toCurrency.symbol;
      });
    }
    ref.listen(amountProvider, (_, text) {
      final balance = switch (fromCurrency) {
        null => null,
        _ => ref.read(apiGetBalanceProvider(fromCurrency.symbol)).value,
      };
      if (currencyPair == null || balance == null || text.isEmpty) {
        ref.read(errorProvider.notifier).set('');
        return;
      }
      final balanceAmount = Decimal.parse(balance);
      final convertedAmount = currencyPair.outAmountBase(text);
      if (convertedAmount > balanceAmount) {
        ref.read(errorProvider.notifier).set(t.exchange.lessBalance);
      } else if (Decimal.parse(text) < currencyPair.range[0]) {
        ref
            .read(errorProvider.notifier)
            .set('${t.exchange.limitAmount}: ${currencyPair.rangeText()}');
      } else if (Decimal.parse(text) > currencyPair.range[1]) {
        ref
            .read(errorProvider.notifier)
            .set('${t.exchange.limitAmount}: ${currencyPair.rangeText()}');
      } else {
        ref.read(errorProvider.notifier).set('');
      }
    });

    final inputFormatter = switch (toCurrency) {
      != null => digitsLimitedDecimalTextInputFormatter(
        13,
        toCurrency.displayPrecision,
      ),
      _ => digitsLimitedDecimalTextInputFormatter(13, 0),
    };
    final error = ref.watch(errorProvider);
    return TextInputView(
      useInverse: true,
      controller: controller,
      title: t.exchange.receivedAmount,
      errorText: error.isEmpty ? null : error,
      placeholder: currencyPair != null
          ? currencyPair.rangeText(showCurrency: false)
          : t.exchange.pAmount,
      trailing: toCurrency != null
          ? Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Text(toCurrency.symbol),
            )
          : null,
      onChanged: (text) {
        ref.read(amountProvider.notifier).set(text);
      },
      inputFormatters: [inputFormatter],
    );
  }
}

/// Summary
class _Summary extends ConsumerWidget with _Providers {
  const _Summary(this.coins);
  final List<ExchangeCurrencyPair> coins;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final toCurrency = ref.watch(exchangeToCurrencyProvider);
    final fromCurrency = ref.watch(exchangeFromCurrencyProvider);
    final amount = ref.watch(amountProvider);

    ExchangeCurrencyPair? currencyPair;
    if (toCurrency != null && fromCurrency != null) {
      currencyPair = coins.firstWhere(
        (e) =>
            e.fromCurrency.symbol == fromCurrency.symbol &&
            e.toCurrency.symbol == toCurrency.symbol,
      );
    }

    final receiveAmount = amount.isNotEmpty && toCurrency != null
        ? '$amount ${toCurrency.symbol}'
        : '--';

    final lossAmount =
        amount.isNotEmpty && fromCurrency != null && currencyPair != null
        ? '${currencyPair.outAmountBase(amount)} ${fromCurrency.symbol}'
        : '--';

    Widget child = Column(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.common.summary, style: textTheme.bodyLarge),
        _SummaryTile(
          isPrimary: false,
          title: '${t.exchange.receivedAmount}: ',
          subtitle: receiveAmount,
        ),
        _SummaryTile(
          isPrimary: false,
          title: '${t.exchange.transferAmount}: ',
          subtitle: lossAmount,
        ),
        _SummaryTile(
          isPrimary: false,
          title: '${t.exchange.rate}: ',
          subtitle: currencyPair?.rateText ?? '--',
        ),
        // const _SummaryTile(
        //   isPrimary: false,
        //   title: 'Fee: ',
        //   subtitle: '--',
        // ),
        _SummaryTile(
          isPrimary: true,
          title: '${t.exchange.debitAmount}: ',
          subtitle: lossAmount,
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
  final List<ExchangeCurrencyPair> coins;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toCurrency = ref.watch(exchangeToCurrencyProvider);
    final fromCurrency = ref.watch(exchangeFromCurrencyProvider);
    final amount = ref.watch(amountProvider);

    var state = ButtonState.disabled;
    final balance = switch (fromCurrency) {
      null => null,
      _ => ref.watch(apiGetBalanceProvider(fromCurrency.symbol)),
    };

    if (toCurrency != null && fromCurrency != null && amount.isNotEmpty) {
      final currencyPair = coins.firstWhere(
        (e) =>
            e.fromCurrency.symbol == fromCurrency.symbol &&
            e.toCurrency.symbol == toCurrency.symbol,
      );
      final balanceAmount = switch (balance) {
        AsyncData(:final value) => value,
        _ => null,
      };
      if (balanceAmount != null) {
        final convertedBalance = Decimal.parse(balanceAmount);
        final convertedAmount = currencyPair.outAmountBase(amount);
        if (convertedAmount > convertedBalance) {
        } else if (Decimal.parse(amount) < currencyPair.range[0]) {
        } else if (Decimal.parse(amount) > currencyPair.range[1]) {
        } else {
          state = ButtonState.enabled;
        }
      }
    }

    final child = StateButton(
      label: t.common.confirm,
      state: state,
      onPressed: () {
        final currencyPair = coins.firstWhere(
          (e) =>
              e.fromCurrency.symbol == fromCurrency!.symbol &&
              e.toCurrency.symbol == toCurrency!.symbol,
        );
        final data = ExchangePreview(
          inCoin: toCurrency!.symbol,
          inAmount: amount,
          outCoin: fromCurrency!.symbol,
          outAmount: currencyPair.outAmountBase(amount).toString(),
          rate: currencyPair.rate.toString(),
          displayRate: currencyPair.rate.toString(),
          bizNo: currencyPair.bizNo,
        );
        context.pushNamed(AppRoute.exchangeConfirm.name, extra: data);
      },
    );
    return SafeArea(minimum: const EdgeInsets.only(bottom: 24), child: child,);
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
        Text(title, style: textStyle),
        Flexible(child: Text(subtitle, style: textStyle)),
      ],
    );
  }
}

mixin _Providers {
  TextInputProvider get amountProvider =>
      textInputProvider(TextInputClan.rechargePhoneNumber);
  StringValueProvider get errorProvider =>
      stringValueProvider(StringValueClan.exchangeError);
}
