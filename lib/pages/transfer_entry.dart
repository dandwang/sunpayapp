import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/routes.dart';

class TransferEntryPage extends StatelessWidget {
  const TransferEntryPage({ super.key });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.greyF5,
      appBar: AppBar(
        title: const Text('Transfers'),
        backgroundColor: AppColors.greyF5,
      ),
      body: Column(
        spacing: 10,
        children: [
          _Tile(
            assetName: 'transfer_sunpay.png',
            title: 'Sunpay 账户',
            subtitle: 'Transfer money to other Sunpay customers',
            onTap: () {
              context.pushNamed(AppRoute.transfer2Sunpay.name);
            },
          ),
          _Tile(
            assetName: 'transfer_bakong.png',
            title: 'Bakong 银行',
            subtitle: 'Transfer to any bank in Bakong network',
            onTap: () {
              context.pushNamed(AppRoute.transfer2BakongBank.name);
            },
          ),
          _Tile(
            assetName: 'transfer_bakong.png',
            title: 'Bakong 钱包',
            subtitle: 'Transfer money to any Bakong account',
            onTap: () {
              context.pushNamed(AppRoute.transfer2BakongWallet.name);
            },
          ),
        ],
      ),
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