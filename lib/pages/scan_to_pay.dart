import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../utils/colors.dart';
import '../common/utils/text.dart';
import '../widgets/buttons.dart';
import '../widgets/cupertino_keyboard.dart';
import '../widgets/wrappers.dart';

enum _Coin {
  khr,
  usd;

  String get code => name.toUpperCase();

  Widget get segment {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(code),
    );
  }

  static Map<_Coin, Widget> get segments {
    return {for (var e in values) e: e.segment};
  }
}

class ScanToPayPage extends StatefulWidget {
  const ScanToPayPage({super.key});

  @override
  State<ScanToPayPage> createState() => _ScanToPayPageState();
}

class _ScanToPayPageState extends State<ScanToPayPage> {
  _Coin _selectedCoin = _Coin.khr;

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
            _keyboard(),
            _action(),
          ],
        ),
      ),
    );
  }

  Widget _bank() {
    return _boxWrapper(
      child: ListTile(
        leading: Image.asset('assets/scan_khqr.png'),
        title: const Text('123'),
        subtitle: const Text('data'),
      ),
    );
  }

  Widget _coinSelection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      child: CupertinoSlidingSegmentedControl<_Coin>(
        backgroundColor: AppColors.background2,
        thumbColor: Colors.white,
        padding: const EdgeInsets.all(4),
        groupValue: _selectedCoin,
        onValueChanged: (coin) {
          setState(() {
            _selectedCoin = coin!;
          });
        },
        children: _Coin.segments,
      ),
    );
  }

  Widget _amount() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            makeText('100', fontSize: 54, weight: AppFontWeight.semiBold),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.orange,
                borderRadius: BorderRadius.circular(14),
              ),
              child: makeText(
                _selectedCoin.code,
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

  Widget _keyboard() {
    return Expanded(
      child: CupertinoNumberKeyboard2(
        onInput: (value) {
          print('input $value');
        },
        onBackspace: () {},
      ),
    );
  }

  Widget _action() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: ActionButton(text: 'Pay Now', onPressed: () {}),
    );
  }

  Widget _boxWrapper({required Widget child}) => BoxWrapper(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    child: child,
  );
}
