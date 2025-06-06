import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/extensions/transfer_mixin.dart';
import 'package:sunpay/models/transfer.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/buttons.dart';

class Transfer2BakongWalletPage extends StatelessWidget with TransferMixin {
  const Transfer2BakongWalletPage({ super.key, });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Transfers'),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          children: [
            buildHeader(
              assetName: 'transfer_bakong.png', 
              title: 'Bakong Send to Local Banks',
            ),
            const SizedBox(height: 10,),
            buildAccount(title: 'Bakong账户'),
            buildCoinSwitcher(),
            const SizedBox(height: 15,),
            buildAmount(),
            buildRemark(),
            buildFavorite(),
            const SizedBox(height: 10,),
            const Divider(
              indent: 15,
              endIndent: 15,
              color: AppColors.greyEE,
              thickness: 0.5,
            ),
            buildSummary(isSunpay: false),
            const SizedBox(height: 30,),
            _SubmitButton(),
          ],
        ),
      ),
    );
  }
}

class _SubmitButton extends ConsumerWidget with TransferMixin {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider(null));
    final amount = ref.watch(amountProvider(null));
    final coin = ref.watch(bakongCoinProvider(null));
    final disabled = account == null || amount == null;
    final state = disabled ? ButtonState.disabled : ButtonState.enabled;
    return StateButton(
      label: 'Transfer', 
      state: state,
      onPressed: () {
        final data = TransferPreview(
          user: account!, 
          amount: amount!, 
          coin: coin.symbol
        );
        context.pushNamed(
          AppRoute.transferConfirm.name, 
          extra: data,
        );
      },
    );
  }
}