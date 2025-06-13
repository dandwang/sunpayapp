import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../extensions/string.dart';
import '../i18n/strings.g.dart';
import '../models/coin.dart';
import '../models/user.dart';
import '../providers/apis.dart';
import '../providers/me.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../widgets/buttons.dart';
import '../widgets/cupertino_keyboard.dart';
import '../widgets/inputs.dart';
import '../widgets/text.dart';
import '../widgets/tiles.dart';
import '../widgets/user.dart';
import '../widgets/wrappers.dart';

class ScanToPayPage extends ConsumerStatefulWidget {
  final String payeeId;
  const ScanToPayPage({super.key, required this.payeeId});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ScanToPayPageState();
}

class _ScanToPayPageState extends ConsumerState<ScanToPayPage> {
  final _selectedCoinNotifier = ValueNotifier(Coin.khr);
  final _amountProvider = stringValueProvider(StringValueClan.scanQrcodeAmount);
  final _remarkProvider = inputProvider(InputClan.remark);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t.finance.scanToPay)),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            _payee(),
            _coinSelection(),
            _amount(),
            _payer(),
            _keyboard(),
            _action(),
          ],
        ),
      ),
    );
  }

  Widget _payee() {
    final payee =
        ref.watch(apiGetPayeeProvider(payeeId: widget.payeeId)).valueOrNull;
    return BoxWrapper(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ListTile(
        leading: OvalAvatar(
          user: payee,
          width: 48,
          height: 48,
        ), //UriImage(payee?.avatar), //Image.asset('assets/scan_khqr.png'),
        title: Text(payee?.nickname ?? ''),
        subtitle: const Text('Bakong Bank'),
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
              _selectedCoinNotifier.value = coin!;
              ref.read(_amountProvider.notifier).set('');
            },
            children: _coinSegments(Coin.paymentCoins),
          );
        },
      ),
    );
  }

  Widget _amount() {
    final amount = ref.watch(_amountProvider);
    return Column(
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
      ],
    );
  }

  Widget _payer() {
    final me = ref.watch(meProvider).valueOrNull;
    final remark = ref.watch(_remarkProvider);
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
                Text(me?.account ?? User.noAccount),
              ],
            ),
          ),
          const AppDivider(margin: EdgeInsets.symmetric(horizontal: 16)),
          InputText(
            inputProvider: _remarkProvider,
            isDense: true,
            prefixIcon: Row(
              children: [
                const SizedBox(width: prefixSpacing),
                Image.asset(
                  'assets/edit.png',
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
              final inputText = ref.read(_amountProvider);
              final target = '$inputText$value';
              if (target.canBeInput(selectedCoin.regExpForInput)) {
                ref.read(_amountProvider.notifier).set(target);
              }
            },
            onBackspace: () {
              final inputText = ref.read(_amountProvider);
              ref.read(_amountProvider.notifier).set(inputText.removeLast);
            },
          );
        },
      ),
    );
  }

  Widget _action() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ActionButton(text: t.finance.payNow, onPressed: () {}),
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
