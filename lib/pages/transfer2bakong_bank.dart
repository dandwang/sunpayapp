import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/extensions/transfer_mixin.dart';
import 'package:sunpay/models/transfer.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/utils/sheets.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/views.dart';

class Transfer2BakongBankPage extends StatelessWidget with TransferMixin {
  const Transfer2BakongBankPage({ super.key, });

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
            _SelectBank(),
            const SizedBox(height: 20,),
            buildAccount(title: '对方银行账号'),
            buildCoinSwitcher(),
            const SizedBox(height: 15,),
            buildAmount(),
            buildRemark(),
            buildFavorite(),
            const Divider(
              indent: 15,
              endIndent: 15,
              color: AppColors.greyEE,
              thickness: 0.5,
            ),
            buildSummary(isSunpay: false),
            const SizedBox(height: 20,),
            _SubmitButton(),
          ],
        ),
      ),
    );
  }
}

class _SelectBank extends ConsumerWidget {
  onBankPick(WidgetRef ref) async {
    showAppSheet(
      ref.context, 
      builder: (_) => _BankSheetView()
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SelectorView(
      title: '对方银行',
      placeholder: 'Select',
      onTap: () => onBankPick(ref),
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

class _BankSheetView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const count = 3;
    Widget child = Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (index) {
        return _BankTile(
          name: 'ABC Bank',
          onTap: () {},
        );
      }),
    );
    child = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 5,),
        Container(
          width: 60,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.greyC5,
            borderRadius: BorderRadius.circular(2)
          ),
        ),
        ListTile(
          leading: Image.asset('assets/bank_card.png'),
          title: const Text('Bank Name'),
        ),
        TextInputView(
          placeholder: 'Search', 
          leading: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.search, color: AppColors.grey8F,),
          ),
          onChanged: (text) {}
        ),
        const SizedBox(height: 10,),
        child
      ],
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16)
        )
      ),
      child: child,
    );
  }
}

class _BankTile extends StatelessWidget {
  const _BankTile({ 
    required this.name,
    required this.onTap
  });
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          minTileHeight: 35,
          contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
          leading: Image.asset('assets/bakong_bank_logo.png'),
          title: Text(name),
          onTap: onTap,
        ),
        const Divider(
          indent: 15,
          endIndent: 15,
          color: AppColors.greyEE,
          thickness: 0,
        ),
      ],
    );
  }
}