import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/providers/me.dart';
import 'package:sunpay/providers/transfer.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/routes.dart';

class TransferEntryPage extends ConsumerWidget {
  const TransferEntryPage({ super.key });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.read(meProvider).value;
    final switchConfig = ref.watch(getTransferSwitchConfigProvider);
    final child = switch (switchConfig) {
      AsyncValue(isLoading: true) => const Center(
        child: CupertinoActivityIndicator(),
      ),
      AsyncData(:final value) => Builder(builder: (_) {
        var index = value.indexWhere((e) => e['bizType'] == 'TRANSFER');
        bool openSunpay = true;
        if (index >= 0) {
          openSunpay = value[index]['mainSwitch'] == 1;
        }

        index = value.indexWhere((e) => e['bizType'] == 'TRANSFER_BANK');
        bool openBank = true;
        if (index >= 0) {
          openBank = value[index]['mainSwitch'] == 1;
        }

        index = value.indexWhere((e) => e['bizType'] == 'TRANSFER_WALLET');
        bool openWallet = true;
        if (index >= 0) {
          openWallet = value[index]['mainSwitch'] == 1;
        }

        return Column(
          spacing: 10,
          children: [
            if (openSunpay)
              _Tile(
                assetName: 'transfer_sunpay.png',
                title: 'Sunpay 账户',
                subtitle: 'Transfer money to other Sunpay customers',
                onTap: () {
                  context.pushNamed(AppRoute.transfer2Sunpay.name);
                },
              ),
            if (openBank)
              _Tile(
                assetName: 'transfer_bakong.png',
                title: 'Bakong 银行',
                subtitle: 'Transfer to any bank in Bakong network',
                onTap: () {
                  context.pushNamed(AppRoute.transfer2BakongBank.name);
                },
              ),
            if (openWallet)
              _Tile(
                assetName: 'transfer_bakong.png',
                title: 'Bakong 钱包',
                subtitle: 'Transfer money to any Bakong account',
                onTap: () {
                  context.pushNamed(AppRoute.transfer2BakongWallet.name);
                },
              ),
          ],
        );
      }),
      _ => const SizedBox()
    };
    return Scaffold(
      backgroundColor: AppColors.greyF5,
      appBar: AppBar(
        title: const Text('Transfers'),
        backgroundColor: AppColors.greyF5,
      ),
      body: child
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.assetName,
    required this.title,
    required this.subtitle,
    required this.onTap
  });
  final String assetName;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    Widget child = ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: 72,
      leading: Image.asset('assets/$assetName'),
      title: Text(
        title,
        style: textTheme.bodyLarge,
      ),
      subtitle: Text(
        subtitle,
        style: textTheme.bodySmall?.copyWith(
          color: AppColors.greyC5
        ),
      ),
      onTap: onTap,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      margin: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6)
      ),
      child: Center(
        child: child,
      ),
    );
  }
}