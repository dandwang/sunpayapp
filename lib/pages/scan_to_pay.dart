import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/me.dart';
import '../utils/colors.dart';
import '../widgets/cupertino_keyboard.dart';
import '../widgets/wrappers.dart';

enum _Coin {
  khr,
  usd;

  Widget get segment {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(name.toUpperCase()),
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
        child: ListView(
          shrinkWrap: true,
          children: [
            const SizedBox(height: 8),
            _boxWrapper(
              child: ListTile(
                leading: Image.asset('assets/scan_khqr.png'),
                title: Text('123'),
                subtitle: Text('data'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: CupertinoSlidingSegmentedControl<_Coin>(
                backgroundColor: AppColors.greyD5,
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
            ),
            _amount(),
            CupertinoNumberKeyboard2(
              onInput: (value) {
                print('input $value');
              },
              onBackspace: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _amount() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [Text('data'), Text('data')],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(26),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text('data'),
        ),
      ],
    );
  }

  Widget _boxWrapper({required Widget child}) => BoxWrapper(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    child: child,
  );
}
