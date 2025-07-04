import 'package:auto_size_text/auto_size_text.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/models/transfer.dart';
import 'package:sunpay/providers/transfer.dart';
import 'package:sunpay/utils/constants.dart';

import '../extensions/string.dart';
import '../i18n/strings.g.dart';
import '../models/coin.dart';
import '../models/order.dart';
import '../models/payee.dart';
import '../models/user.dart';
import '../providers/apis.dart';
import '../providers/me.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../widgets/buttons.dart';
import '../widgets/cupertino_keyboard.dart';
import '../widgets/images.dart';
import '../widgets/inputs.dart';
import '../widgets/text.dart';
import '../widgets/tiles.dart';
import '../widgets/wrappers.dart';
import 'payment_process.dart';
import 'pin_code_verify.dart';

class ScanToPayPage extends ConsumerStatefulWidget {
  final String qrcode;
  final Payee payee;
  const ScanToPayPage({super.key, required this.qrcode, required this.payee});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ScanToPayPageState();
}

mixin _Providers {
  StringValueProvider get amountProvider => stringValueProvider(StringValueClan.scanQrcodeAmount);
  InputProvider get remarkProvider => inputProvider(InputClan.remark);
}

class _ScanToPayPageState extends ConsumerState<ScanToPayPage> with _Providers {
  final _selectedCoinNotifier = ValueNotifier<Coin>(Coin.usd);

  @override
  void initState() {
    super.initState();

    if (widget.payee.coin case final coin?) {
      _selectedCoinNotifier.value = coin;
    }
    Future(() {
      ref.read(amountProvider.notifier).set(widget.payee.amount ?? '');
    });
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.payee.amount == null || widget.payee.amount!.isEmpty;
    final coin = _selectedCoinNotifier.value.symbol;
    final limits = ref.watch(apiBakongQrcodeAmountLimitProvider(coin: coin,),);
    final limitView = switch (limits) {
      AsyncData(:final value) => SizedBox(
        height: 20,
        child: Center(
          child: Text(
            '${t.exchange.limitAmount}: ${value['minAmount']}~${value['maxAmount']} $coin',
            style: const TextStyle(color: AppColors.primary),
          ),
        )
      ),
      _ => const SizedBox(height: 20,),
    };
    return Scaffold(
      appBar: AppBar(
        title: Image.asset('$assetPath/scan2pay_title.png'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            _payee(),
            // if (disabled)
            //   _coinSelection(),
            const SizedBox(height: 20,),
            _amount(),
            limitView,
            _payer(),
            if (disabled)
              _keyboard(),
          ],
        ),
      ),
      bottomNavigationBar: _SubmitButton(
        coin: _selectedCoinNotifier,
        account: widget.payee.account,
        qrCode: widget.qrcode,
      ),
    );
  }

  Widget _payee() {
    return BoxWrapper(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ListTile(
        leading: UriImage(widget.payee.bankIcon, size: 48),
        title: Text(widget.payee.bakongAccount),
        subtitle: Text(widget.payee.bank),
      ),
    );
  }

  Widget _coinSelection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      child: ValueListenableBuilder(
        valueListenable: _selectedCoinNotifier,
        builder: (context, selectedCoin, _) {
          return CupertinoSlidingSegmentedControl(
            backgroundColor: AppColors.background2,
            thumbColor: Colors.white,
            padding: const EdgeInsets.all(4),
            groupValue: selectedCoin,
            onValueChanged: (coin) {
              if (widget.payee.symbol != null) {
                // can't select coin
                return;
              }
              _selectedCoinNotifier.value = coin!;
              ref.read(amountProvider.notifier).set('');
            },
            children: _coinSegments(Coin.paymentCoins),
          );
        },
      ),
    );
  }

  Widget _amount() {
    final amount = ref.watch(amountProvider);
    // final provider = apiBakongQrcodeAmountLimitProvider(
    //   coin: _selectedCoinNotifier.value.symbol,
    // );
    // final maxAmount = ref.watch(provider);
    // final limitView = switch (maxAmount) {
    //   AsyncData(:final value) => Text('${t.exchange.limitAmount}: 0~$value ${_selectedCoinNotifier.value.symbol}'),
    //   _ => const SizedBox(),
    // };
    return Column(
      spacing: 20,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              child: AutoSizeText(
                amount.isEmpty ? '0' : amount,
                style: makeTextStyle(
                  fontSize: 54,
                  weight: AppFontWeight.semiBold,
                ),
                maxLines: 1,
              ),
            ),
            const SizedBox(width: 4),
            Container(
              height: 24,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.orange,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ValueListenableBuilder(
                valueListenable: _selectedCoinNotifier,
                builder: (context, selectedCoin, _) {
                  return AppText(
                    selectedCoin.symbol,
                    color: Colors.white,
                    size: AppFontSize.small,
                    weight: AppFontWeight.medium,
                  );
                },
              ),
            ),
          ],
        ),
        // limitView,
      ],
    );
  }

  Widget _payer() {
    final me = ref.watch(meProvider).valueOrNull;
    ref.watch(remarkProvider);
    const iconSize = 16.0;
    const prefixSpacing = 16.0;
    return BoxWrapper(
      margin: const EdgeInsets.all(16),
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                AppText(t.finance.payFrom, color: AppColors.hintText),
                const SizedBox(width: 8),
                Text(me?.displayedAccount ?? User.noAccount),
              ],
            ),
          ),
          const AppDivider(margin: EdgeInsets.symmetric(horizontal: 16)),
          InputText(
            inputProvider: remarkProvider,
            isDense: true,
            prefixIcon: Row(
              children: [
                const SizedBox(width: prefixSpacing),
                Image.asset(
                  '$assetPath/edit.png',
                  width: iconSize,
                  height: iconSize,
                ),
              ],
            ),
            prefixIconConstraints: BoxConstraints.tight(
              const Size(prefixSpacing + iconSize, iconSize),
            ),
            hintText: t.common.remark,
          ),
        ],
      ),
    );
  }

  Widget _keyboard() {
    return Expanded(
      child: ValueListenableBuilder(
        valueListenable: _selectedCoinNotifier,
        builder: (context, selectedCoin, _) {
          return CupertinoNumberKeyboard2(
            showDot: selectedCoin.allowInputDecimalPoint,
            onInput: (value) {
              final inputText = ref.read(amountProvider);
              final target = '$inputText$value';
              if (target.canBeInput(selectedCoin.regExpForInput)) {
                ref.read(amountProvider.notifier).set(target);
                availableAmount(target);
              }
            },
            onBackspace: () {
              final inputText = ref.read(amountProvider);
              ref.read(amountProvider.notifier).set(inputText.removeLast);
              availableAmount(inputText);
            },
          );
        },
      ),
    );
  }

  void availableAmount(String amount) {
    if (amount.isEmpty) {
      return;
    }
    final provider = apiBakongQrcodeAmountLimitProvider(
      coin: _selectedCoinNotifier.value.symbol,
    );
    final maxAmount = ref.read(provider).valueOrNull;
    if (maxAmount != null) {
      final decimalAmount = Decimal.parse(amount);
      // if (Decimal.parse(maxAmount) < decimalAmount) {
      //   showToast('${t.exchange.limitAmount}: $maxAmount');
      // }
    }
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {
  _SubmitButton({
    required this.coin,
    required this.account,
    required this.qrCode
  });
  final ValueNotifier<Coin> coin;
  final String account;
  final String qrCode;

  bool isAvailable(Map limits, String amount) {
    final decimalAmount = Decimal.parse(amount);
    return Decimal.parse(limits['minAmount']) > decimalAmount ||
        Decimal.parse(limits['maxAmount']) < decimalAmount;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final limits = ref.watch(apiBakongQrcodeAmountLimitProvider(coin: coin.value.symbol));
    var buttonState = switch (limits) {
      AsyncData() => ButtonState.enabled,
      AsyncLoading() => ButtonState.disabled,
      _ => ButtonState.enabled,
    };
    final amount = ref.watch(amountProvider);
    if (amount.isEmpty || amount == '0') {
      buttonState = ButtonState.disabled;
    } else {
      buttonState = switch (limits) {
        AsyncData(:final value) => isAvailable(value, amount)
          ? ButtonState.disabled
          : ButtonState.enabled,
        AsyncLoading() => ButtonState.disabled,
        _ => ButtonState.enabled,
      };
    }
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      child: StateButton(
        label: t.finance.payNow,
        state: buttonState,
        onPressed: () async {
          final pinCode = await showPinCodeVerify(ref);
          if (pinCode == null) return;
          final symbol = coin.value.symbol;
          final amount = ref.read(amountProvider);
          final remark = ref.read(remarkProvider);
          BakongOrder? order;
          await showPaymentProcess(
            context: context,
            accountId: account,
            asyncPayment: () async {
              try {
                order = await ref.read(
                  apiCreateBakongQrcodeOrderProvider(
                    symbol: symbol,
                    amount: amount,
                    qrcode: qrCode,
                    remark: remark
                  ).future,
                );
                // sign order
                final signature = await ref.read(
                  apiClientSignProvider(clientSign: order!.clientSign).future,
                );
                // pay order
                await ref.read(
                  apiPayBakongQrcodeOrderProvider(
                    bakongNo: order!.bakongNo,
                    password: pinCode,
                    clientSign: signature,
                  ).future,
                );
                final result = await ref.read(getScanToPayOrderProvider(order!.bakongNo).future);
                return result;
              } catch (e) {
                showErrorToast(e);
                return ScanToPayResult.failed(order?.bakongNo ?? account);
              }
            },
          );
        },
      ),
    );
  }
}

Map<Coin, Widget> _coinSegments(List<Coin> coins) {
  return {
    for (var coin in coins)
      coin: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(coin.symbol),
      ),
  };
}
