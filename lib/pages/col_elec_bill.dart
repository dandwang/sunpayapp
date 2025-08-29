import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_view/photo_view.dart';

import '../extensions/text_style.dart';
import '../i18n/strings.g.dart';
import '../models/cost_of_living.dart';
import '../models/payment.dart';
import '../pages/payment_process.dart';
import '../pages/pin_code_verify.dart';
import '../providers/apis.dart';
import '../providers/cost_of_living.dart';
import '../providers/inputs.dart';
import '../providers/pay_crypto.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../utils/pay_crypto.dart';
import '../utils/sheets.dart';
import '../widgets/buttons.dart';
import '../widgets/sheets.dart';
import '../widgets/views.dart';
import '../common/text_input_formatters.dart';
import '../common/regular_expressions.dart';

/// 电费
class ElecBillPage extends ConsumerWidget {
  const ElecBillPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(getElecBillConfigProvider);
    final child = switch (config) {
      AsyncValue(isLoading: true) => const Center(
        child: CupertinoActivityIndicator(),
      ),
      AsyncData(:final value) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          children: [
            _Header(),
            _BillNumberInput(value),
            _AmountInput(data: value),
            _CoinSelector(),
            // _AddToFavorite(),
            const SizedBox(height: 20),
            const Divider(
              indent: 15,
              endIndent: 15,
              color: AppColors.greyEE,
              thickness: 0.5,
            ),
            _Summary(value),
            const SizedBox(height: 20),
            _BottonHints(),
            const SizedBox(height: 30),
            _SubmitButton(),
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
                ref.invalidate(getElecBillConfigProvider);
              },
              label: Text(t.common.reload),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      ),
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(t.costOfLiving.elec.selfSample),
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: child,
      ),
    );
  }
}

/// Header
class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Image.asset('assets/light_yellow.png'),
          title: Text(
            t.costOfLiving.elec.self,
            style: const TextStyle().large().w500(),
          ),
        ),
        const Divider(
          indent: 15,
          endIndent: 15,
          color: AppColors.greyEE,
          thickness: 0.5,
        ),
      ],
    );
  }
}

class _BillNumberInput extends ConsumerWidget with _Providers {
  const _BillNumberInput(this.data);
  final ElecBillConfig data;

  showDemoImage({required BuildContext context, required String url}) {
    showGeneralDialog(
      context: context,
      pageBuilder: (context, _, __) {
        return PhotoView(
          imageProvider: NetworkImage(url),
          maxScale: PhotoViewComputedScale.contained * 2,
          minScale: PhotoViewComputedScale.contained,
          backgroundDecoration: const BoxDecoration(color: Colors.black),
          onTapUp: (_, __, ___) {
            Navigator.of(context).pop();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(errorProvider);
    final inputView = TextInputView(
      title: t.costOfLiving.serialNo,
      placeholder: t.costOfLiving.serialNoPlaceholder(
        min: data.minLen,
        max: data.maxLen,
      ),
      errorText: error.isEmpty ? null : error,
      maxLength: data.maxLen,
      // leading: const Text(
      //   ' WWPS ',
      //   style: TextStyle(fontSize: 15, color: AppColors.primary),
      // ),
      onChanged: (text) {
        ref.read(billNoProvider.notifier).set(text);
      },
      // inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9]'))],
    );
    return Stack(
      children: [
        inputView,
        Positioned(
          top: 0,
          right: 15,
          height: 25,
          child: GestureDetector(
            onTap: () {
              showDemoImage(context: context, url: data.demo);
            },
            child: Text(
              t.costOfLiving.demo,
              style: const TextStyle().bold().colored(AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}

class _CoinSelector extends ConsumerWidget {
  onCoinPick(WidgetRef ref) async {
    final selectedCoin = ref.watch(colSelectedCoinProvider);
    final config = ref.read(getElecBillConfigProvider).valueOrNull!;
    final coin = await showAppSheet<String>(
      ref.context,
      builder:
          (_) => ListTileSheet(
            title: t.transfer.pickCoin,
            items: config.coins,
            selectedItem: selectedCoin,
          ),
    );
    if (coin != null) {
      ref.read(colSelectedCoinProvider.notifier).set(coin);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(colSelectedCoinProvider);
    return SelectorView(
      title: t.costOfLiving.coin,
      placeholder: t.costOfLiving.pCoin,
      value: coin,
      onTap: () => onCoinPick(ref),
    );
  }
}

class _AmountInput extends ConsumerWidget with _Providers {
  const _AmountInput({required this.data});
  final ElecBillConfig data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allCurrencies = ref.watch(apiGetCurrenciesProvider);
    final inputFormater = switch (allCurrencies) {
      AsyncData(:final value) =>
        digitsLimitedDecimalTextInputFormatter(
          13,
          value.firstWhere((e) => e.currency == data.coin).displayDecimals,
        ),
      _ => digitsLimitedDecimalTextInputFormatter(13, 0),
    };

    return TextInputView(
      title: '${t.costOfLiving.billAmount} (${data.coin})',
      placeholder: t.costOfLiving.amountPlaceholder,
      // maxLength: data.maxLen,
      onChanged: (text) {
        ref.read(amountProvider.notifier).set(text);
      },
      inputFormatters: [inputFormater],
    );
  }
}

/// Favorite
// class _AddToFavorite extends ConsumerWidget with _Providers {
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final textStyle = Theme.of(context).textTheme.bodyMedium;
//     final added = ref.watch(isFavoriteProvider);
//     if (added) {
//       ref.listen(favoriteRemarkProvider, (_, __) {});
//     }
//     return Container(
//       height: 44,
//       padding: const EdgeInsets.symmetric(horizontal: 15),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           if (added)
//             Expanded(
//               child: TextInputView(
//                 margin: const EdgeInsets.only(right: 15),
//                 placeholder: t.recharge.pName,
//                 ignoreError: true,
//                 onChanged: (text) {},
//               ),
//             )
//           else
//             Text(t.recharge.addToFavorite, style: textStyle,),
//           CupertinoSwitch(
//             value: added,
//             onChanged: (_) {
//               ref.read(isFavoriteProvider.notifier).set(!added);
//             }
//           ),
//         ],
//       ),
//     );
//   }
// }

/// Summary
class _Summary extends ConsumerWidget with _Providers {
  _Summary(this.data);
  final ElecBillConfig data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final currencies = ref.watch(apiGetCurrenciesProvider).valueOrNull;
    final coin = ref.watch(colSelectedCoinProvider);
    final amount = ref.watch(amountProvider);
    String billAmount = '--';
    String rate = '--';
    if (amount.isNotEmpty && coin != null && currencies != null) {
      final baseIndex = currencies.indexWhere((e) => e.currency == data.coin);
      final billIndex = currencies.indexWhere((e) => e.currency == coin);
      if (baseIndex >= 0 && billIndex >= 0) {
        final baseCoin = currencies[baseIndex];
        final billCoin = currencies[billIndex];
        if (baseIndex == billIndex) {
          billAmount = '$amount $coin';
        } else {
          final baseAmount = Decimal.parse(amount);
          final baseRate = Decimal.parse(baseCoin.liveRate);
          final billRate = Decimal.parse(billCoin.liveRate);
          final converted =
              billRate *
              Decimal.parse((baseAmount / baseRate).toDouble().toString());
          // final converted = billRate * (baseAmount / baseRate).toDecimal(scaleOnInfinitePrecision: billCoin.calculateDecimals);
          billAmount =
              '${converted.ceil(scale: billCoin.displayDecimals)} $coin';
          rate =
              '1 ${billCoin.currency} = ${(baseRate / billRate).toDecimal(scaleOnInfinitePrecision: billCoin.displayDecimals)} ${data.coin}';
        }
      }
    }
    Widget child = Column(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.common.summary, style: textTheme.bodyLarge),
        _SummaryTile(
          isPrimary: false,
          title: '${t.costOfLiving.billAmount}: ',
          subtitle: amount.isNotEmpty ? '$amount ${data.coin}' : '--',
        ),
        if (coin != data.coin)
          Column(
            spacing: 10,
            children: [
              _SummaryTile(
                isPrimary: false,
                title: '${t.costOfLiving.payAmount}: ',
                subtitle: billAmount,
              ),
              _SummaryTile(
                isPrimary: false,
                title: '${t.costOfLiving.rate}: ',
                subtitle: rate,
              ),
            ],
          ),
        _SummaryTile(
          isPrimary: true,
          title: '${t.costOfLiving.debitAmount}:',
          subtitle: billAmount,
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: child,
    );
  }
}

class _BottonHints extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    late final textStyle = Theme.of(context).textTheme.bodyMedium;
    final desc = ref.watch(fetchBillsDescriptionProvider(ColMode.elec));
    return switch (desc) {
      AsyncData(:final value) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        margin: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFAE5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text(
            //   t.bills.introduce,
            //   style: textStyle,
            // ),
            Text(
              value.bizDesc ?? '--',
              style: textStyle?.copyWith(color: const Color(0xFFF66F00)),
            ),
          ],
        ),
      ),
      _ => const SizedBox(),
    };
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {
  onSubmit(WidgetRef ref) async {
    final config = ref.read(getElecBillConfigProvider).value!;
    final amount = ref.read(amountProvider);
    final dAmount = Decimal.parse(amount);
    if (dAmount < Decimal.parse(config.minAmount) ||
        dAmount > Decimal.parse(config.maxAmount)) {
      showToast(
        t.costOfLiving.toast.amountLimit(
          min: config.minAmount,
          max: config.maxAmount,
        ),
      );
      return;
    }

    final allCurrencies = ref.read(apiGetCurrenciesProvider).valueOrNull;
    if (allCurrencies != null) {
      final m =
          allCurrencies.firstWhere((e) => e.currency == config.coin).displayDecimals;
      final hasMatch = regexDigitsLimitedDecimal(13, m).hasMatch(amount);
      if (!hasMatch) {
        showToast(t.transfer.amountPrecision(m: m));
        return;
      }
    }

    try {
      final data = {
        'amount': ref.read(amountProvider),
        'billNo': ref.read(billNoProvider),
        'payCurrency': ref.read(colSelectedCoinProvider),
      };
      ref.read(loadingProvider.notifier).set(true);
      var order = await ref.read(createElecBillOrderProvider(data).future);
      ref.read(loadingProvider.notifier).set(false);
      final pinCode = await showPinCodeVerify(ref);
      if (pinCode != null) {
        showPaymentProcess(
          context: ref.context,
          accountId: ref.read(billNoProvider),
          asyncPayment: () async {
            String orderId = order['orderNo'];
            try {
              final cryptoObj = PayCrypto();
              await ref.read(guardSafeProvider(cryptoObj).future);
              order['clientSign'] = cryptoObj.sign(order['clientSign']);
              order['payPassword'] = pinCode;
              await ref.read(payElecBillOrderProvider(order).future);
              final result = await ref.read(
                getElecBillOrderProvider(order['orderNo']).future,
              );
              return result;
            } catch (e) {
              if (ref.context.mounted) {
                showErrorToast(e);
              }
              return ColBillResult.failed(orderId, PaymentType.elecBill);
            }
          },
        );
      }
    } catch (e) {
      if (ref.context.mounted) {
        showErrorToast(e);
        ref.read(loadingProvider.notifier).set(false);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.read(getElecBillConfigProvider).value!;
    final amount = ref.watch(amountProvider);
    final billNo = ref.watch(billNoProvider);
    final coin = ref.watch(colSelectedCoinProvider);
    final loading = ref.watch(loadingProvider);
    var state =
        coin == null || billNo.isEmpty || amount.isEmpty
            ? ButtonState.disabled
            : ButtonState.enabled;
    if (config.minLen > billNo.length) {
      state = ButtonState.disabled;
    }
    return StateButton(
      label: t.common.submit,
      state: loading ? ButtonState.loading : state,
      onPressed: () => onSubmit(ref),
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
    var textStyle =
        isPrimary
            ? Theme.of(context).textTheme.bodyMedium
            : Theme.of(context).textTheme.bodySmall;
    textStyle = textStyle?.copyWith(
      color: isPrimary ? AppColors.primary : AppColors.grey8F,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: textStyle),
        Text(subtitle, style: textStyle),
      ],
    );
  }
}

mixin _Providers {
  TextInputProvider get billNoProvider => textInputProvider(TextInputClan.wwps);
  TextInputProvider get amountProvider => textInputProvider(TextInputClan.wwpsAmount);
  StringValueProvider get errorProvider =>
      stringValueProvider(StringValueClan.rechargeError);
  TextInputProvider get favoriteRemarkProvider => textInputProvider(TextInputClan.remark);
  BoolValueProvider get isFavoriteProvider =>
      boolValueProvider(BoolValueClan.addFavorite);
  BoolValueProvider get loadingProvider =>
      boolValueProvider(BoolValueClan.rechargeLoading);
}
