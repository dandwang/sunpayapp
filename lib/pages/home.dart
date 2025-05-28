import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/utils/sheets.dart';
import 'package:sunpay/widgets/sheets.dart';

import '../i18n/strings.g.dart';
import '../models/coin.dart';
import '../widgets/buttons.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(t.navigationBar.home),
        actions: [
          IconButton(
            onPressed: () async {
              // showToast('验证码错误');
              showSheet(context, builder:(p0) => EditAvatarSheet());
              // final coins = [Coin.usd, Coin.khr];
              // final selectedCoin = await showSheet<Coin>(
              //   context,
              //   builder:
              //       (_) => SelectCoinSheet(
              //         coins: coins,
              //         initialSelectedCoin: Coin.usd,
              //       ),
              // );
              // print('selected coin $selectedCoin');
            },
            icon: const Icon(Icons.music_video),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              alignment: Alignment.centerLeft,
              child: Image.asset('assets/home_logo.png'),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ColumnButton(icon: 'assets/home_khqr.png', text: 'KHQR'),
                  ColumnButton(
                    icon: 'assets/home_account.png',
                    text: 'Accounts',
                  ),
                  ColumnButton(
                    icon: 'assets/home_favorite.png',
                    text: 'Favorites',
                  ),
                  ColumnButton(
                    icon: 'assets/home_transfer.png',
                    text: 'Transfer',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
