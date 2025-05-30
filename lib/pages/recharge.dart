import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/extensions/text_style.dart';
import 'package:sunpay/models/coin.dart';
import 'package:sunpay/models/payment.dart';
import 'package:sunpay/models/recharge.dart';
import 'package:sunpay/pages/payment_process.dart';
import 'package:sunpay/pages/pin_code_verify.dart';
import 'package:sunpay/providers/recharge.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/utils/sheets.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/sheets.dart';
import 'package:sunpay/widgets/views.dart';

class RechargePage extends StatelessWidget {
  const RechargePage({ super.key });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('充值'),
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          children: [
            _Header(),
            _PhoneNumberInput(),
            _CoinSelector(),
            const SizedBox(height: 20,),
            _AmountSelector(),
            const SizedBox(height: 20,),
            _AddToFavorite(),
            const Divider(
              indent: 15,
              endIndent: 15,
              color: AppColors.greyEE,
              thickness: 0.5,
            ),
            _Summary(),
            const SizedBox(height: 30,),
            _SubmitButton(),
          ],
        ),
      ),
    );
  }
}

/// Header
class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Image.asset('assets/transfer_trans.png'),
          title: Text(
            'Mobile Top-up',
            style: const TextStyle().large().w500(),
          ),
        ),
        const Divider(
          indent: 15,
          endIndent: 15,
          color: AppColors.greyEE,
          thickness: 0.5,
        )
      ],
    );
  }
}

class _PhoneNumberInput extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextInputView(
      title: 'Mobile Number',
      placeholder: 'Enter', 
      onChanged: (text) {},
    );
  }
}

class _CoinSelector extends ConsumerWidget {

  onCoinPick(WidgetRef ref) async {
    final selectedCoin = ref.watch(rechargeCoinProvider);
    final coin = await showSheet<Coin>(
      ref.context, 
      builder: (_) => SelectCoinSheet(
        coins: [Coin.usd, Coin.khr],
        initialSelectedCoin: selectedCoin,
      )
    );
    if (coin != null) {
      ref.read(rechargeCoinProvider.notifier).set(coin);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(rechargeCoinProvider);
    return SelectorView(
      title: '选择付款币种',
      placeholder: 'Select',
      value: coin?.code,
      onTap: () => onCoinPick(ref),
    );
  }
}

class _AmountSelector extends ConsumerWidget with _Providers {

  onAmountPick(WidgetRef ref) async {
    showSheet(
      ref.context, 
      builder: (_) {
        return _AmountSheet();
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SelectorView(
      title: '充值金额',
      placeholder: '选择金额',
      onTap: () => onAmountPick(ref),
    );
  }
}

/// Favorite
class _AddToFavorite extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    final added = ref.watch(isFavoriteProvider);
    if (added) {
      ref.listen(favoriteRemarkProvider, (_, __) {});
    }
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (added)
            Expanded(
              child: TextInputView(
                margin: const EdgeInsets.only(right: 15),
                placeholder: 'Enter name', 
                ignoreError: true,
                onChanged: (text) {},
              ),
            )
          else
            Text('Add to Favorites', style: textStyle,),
          CupertinoSwitch(
            value: added, 
            onChanged: (_) {
              ref.read(isFavoriteProvider.notifier).set(!added);
            }
          ),
        ],
      ),
    );
  }
}

/// Summary
class _Summary extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    Widget child = Column(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('摘要', style: textTheme.bodyLarge,),
        const _SummaryTile(
          isPrimary: false, 
          title: '付款金额: ', 
          subtitle: '--'
        ),
        const _SummaryTile(
          isPrimary: false, 
          title: '手续费: ', 
          subtitle: '--'
        ),
        const _SummaryTile(
          isPrimary: true, 
          title: 'Debit Amount:', 
          subtitle: '--'
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: child,
    );
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {

  onSubmit(WidgetRef ref) async {
    final phoneNumber = ref.read(phoneNumberProvider);
    final verified = await showPinCodeVerify(ref.context);
    if (verified == true) {
      showPaymentProcess(
        context: ref.context, 
        accountId: phoneNumber, 
        asyncPayment: () async {
          await Future.delayed(const Duration(seconds: 3));
          return RechargeResult(orderId: '123', status: PaymentStatus.succeed);
        }
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StateButton(
      label: 'Pay now', 
      state: ButtonState.enabled,
      onPressed: () => onSubmit(ref),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({ 
    required this.isPrimary,
    required this.title,
    required this.subtitle,
  });
  final bool isPrimary;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    var textStyle = isPrimary 
      ? Theme.of(context).textTheme.bodyMedium
      : Theme.of(context).textTheme.bodySmall;
    textStyle = textStyle?.copyWith(
      color: isPrimary ? AppColors.primary : AppColors.grey8F,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: textStyle,),
        Text(subtitle, style: textStyle,),
      ],
    );
  }
}

mixin _Providers {
  InputProvider get phoneNumberProvider => inputProvider(InputFamilies.confirmPassword);
  InputProvider get favoriteRemarkProvider => inputProvider(InputFamilies.remark);
  BoolValueProvider get isFavoriteProvider => boolValueProvider(BoolValueFamilies.addFavorite);
}

class _AmountSheet extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size.width;
    const columns = 5;
    final itemWidth = (size - 30 - (columns - 1) * 10) / columns;

    Widget child = Column(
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
          title: Text(
            'Select amount',
            style: const TextStyle().large(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(10, (index) {
              return _AmountTile(
                '$index', 
                width: itemWidth,
                onTap: () {
                  Navigator.of(context, rootNavigator: true).pop('$index');
                },
              );
            }),
          ),
        ),
        const SizedBox(height: 24,)
      ],
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.greyF6,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16)
        )
      ),
      child: child,
    );
  }
}

class _AmountTile extends StatelessWidget {
  const _AmountTile(this.value, { 
    required this.width,
    required this.onTap
  });
  final String value;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Widget child = SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: 1.2,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6)
          ),
          child: Center(
            child: Text(
              '\$ $value', 
              style: const TextStyle().medium().black(),
            ),
          ),
        ),
      ),
    );
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: child, 
    );
  }
}