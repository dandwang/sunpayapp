import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/models/exchange.dart';
import 'package:sunpay/models/payment.dart';
import 'package:sunpay/pages/payment_process.dart';
import 'package:sunpay/pages/pin_code_verify.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/buttons.dart';

class ExchangeConfirmPage extends StatelessWidget {
  const ExchangeConfirmPage({ super.key });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const _TopView(data: {}),
          const Spacer(),
          _SubmitButton(),
          const SizedBox(height: 24,),
        ],
      ),
    );
  }
}

class _TopView extends StatelessWidget {
  const _TopView({ required this.data });
  final Map data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      spacing: 5,
      children: [
        Image.asset('assets/exchange_confirm.png'),
        Text(
          '你正在尽心外汇兑换',
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.text
          ),
        ),
        SizedBox(
          height: 25,
          child: Row(
            spacing: 5,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '付款1000', 
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.text,
                  fontSize: 20,
                ),
              ),
              Text(
                'KHR',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.grey8F,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20,),
        SizedBox(
          height: 25,
          child: Row(
            spacing: 5,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '获得: 50', 
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontSize: 20,
                ),
              ),
              Text(
                'USD',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.grey8F,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SubmitButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StateButton(
      label: 'Confirm',
      state: ButtonState.enabled,
      onPressed: () async {
        final verified = await showPinCodeVerify(context);
        if (verified == true) {
          await showPaymentProcess(
            context: context, 
            accountId: 'USD - KHR', 
            asyncPayment: () async {
              await Future.delayed(const Duration(seconds: 3));
              return ExchangeResult(
                orderId: '123', 
                status: PaymentStatus.succeed, 
              );
            }
          );
        }
      },
    );
  }
}