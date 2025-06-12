import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/extensions/string.dart';
import 'package:sunpay/providers/me.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/widgets/inputs.dart';
import 'package:sunpay/widgets/tiles.dart';

import '../i18n/strings.g.dart';
import '../models/coin.dart';
import '../models/user.dart';
import '../utils/colors.dart';
import '../common/utils/text.dart';
import '../widgets/buttons.dart';
import '../widgets/cupertino_keyboard.dart';
import '../widgets/wrappers.dart';

final _amountProvider = stringValueProvider(StringValueClan.scanQrcodeAmount);

Map<Coin, Widget> makeSegments(List<Coin> coins) {
  return {
    for (var coin in coins)
      coin: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(coin.symbol),
      ),
  };
}

class ScanToPayPage extends ConsumerStatefulWidget {
  const ScanToPayPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ScanToPayPageState();
}

class _ScanToPayPageState extends ConsumerState<ScanToPayPage> {
  final _remarkProvider = inputProvider(InputClan.remark);
  Coin _selectedCoin = Coin.khr;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('扫码支付')),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            _bank(),
            _coinSelection(),
            _amount(),
            _payerInfo(),
            _keyboard(),
            _action(),
          ],
        ),
      ),
    );
  }

  Widget _bank() {
    return BoxWrapper(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ListTile(
        leading: Image.asset('assets/scan_khqr.png'),
        title: const Text('Lucy Fan'),
        subtitle: const Text('ACLEDA Bank Plc'),
      ),
    );
  }

  Widget _coinSelection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      child: CupertinoSlidingSegmentedControl<Coin>(
        backgroundColor: AppColors.background2,
        thumbColor: Colors.white,
        padding: const EdgeInsets.all(4),
        groupValue: _selectedCoin,
        onValueChanged: (coin) {
          setState(() {
            _selectedCoin = coin!;
          });
        },
        children: makeSegments(Coin.paymentCoins),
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
            makeText(
              amount.isEmpty ? '0' : amount,
              fontSize: 54,
              weight: AppFontWeight.semiBold,
            ),
            const SizedBox(width: 4),
            Container(
              height: 24,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.orange,
                borderRadius: BorderRadius.circular(14),
              ),
              child: makeText(
                _selectedCoin.symbol,
                color: Colors.white,
                size: AppFontSize.small,
                weight: AppFontWeight.medium,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(26),
            borderRadius: BorderRadius.circular(6),
          ),
          child: makeText(
            'Debit Amount: 0.25 USD（0.72）',
            color: AppColors.orange,
            size: AppFontSize.small,
            weight: AppFontWeight.medium,
          ),
        ),
      ],
    );
  }

  Widget _payerInfo() {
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
                makeText('Pay from:', color: AppColors.hintText),
                const SizedBox(width: 8),
                Text(me?.account ?? User.noAccount),
                const Spacer(),
                SizedBox(
                  height: 24,
                  child: FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      foregroundColor: AppColors.orange,
                      backgroundColor: AppColors.orange.withAlpha(26),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      textStyle: makeTextStyle(
                        size: AppFontSize.small,
                        weight: AppFontWeight.medium,
                      ),
                    ),
                    child: const Row(
                      children: [
                        Text('USD'),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.orange,
                        ),
                      ],
                    ),
                  ),
                ),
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
      child: CupertinoNumberKeyboard2(
        onInput: (value) {
          final inputText = ref.read(_amountProvider);
          final target = '$inputText$value';
          if (target.isAllowedToEnter(null)) {
            ref.read(_amountProvider.notifier).set(target);
          }
        },
        onBackspace: () {
          final inputText = ref.read(_amountProvider);
          if (inputText.isNotEmpty) {
            ref
                .read(_amountProvider.notifier)
                .set(inputText.substring(0, inputText.length - 1));
          }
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
