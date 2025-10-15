import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../extensions/transfer_mixin.dart';
import '../i18n/strings.g.dart';
import '../models/transfer.dart';
import '../utils/colors.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';

class Transfer2BakongWalletPage extends StatelessWidget with TransferMixin {
  const Transfer2BakongWalletPage({super.key});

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
              title: 'Bakong Send to Wallet',
            ),
            const SizedBox(height: 10),
            buildAccount(
              title: t.transfer.bakongAccount,
              showAccountName: true,
              mode: TransferMode.bakongWallet,
            ),
            const SizedBox(height: 15),
            buildAmount(mode: TransferMode.bakongWallet),
            const SizedBox(height: 15),
            buildRemark(isRequired: true),
            // buildFavorite(),
            const SizedBox(height: 10),
            const Divider(
              indent: 15,
              endIndent: 15,
              color: AppColors.greyEE,
              thickness: 0.5,
            ),
            buildSummary(mode: TransferMode.bakongWallet,),
            const SizedBox(height: 30),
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
    final coin = ref.watch(selectedCoinProvider('TRANSFER_WALLET'));
    final disabled = account == null || amount == null;
    final state = disabled ? ButtonState.disabled : ButtonState.enabled;
    return StateButton(
      label: 'Transfer',
      state: state,
      onPressed: () {
        final data = TransferPreview(
          user: account!,
          amount: amount!,
          coin: coin.value?.currencyCode ?? '--',
        );
        context.pushNamed(AppRoute.transferConfirm.name, extra: data);
      },
    );
  }
}
