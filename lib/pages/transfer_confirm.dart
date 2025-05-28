import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/models/payment.dart';
import 'package:sunpay/models/transfer.dart';
import 'package:sunpay/pages/payment_process.dart';
import 'package:sunpay/pages/pin_code_verify.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/buttons.dart';

/// 转账确认
class TransferConfirmPage extends StatelessWidget {
  const TransferConfirmPage({ 
    super.key, 
    required this.data,
  });
  final TransferPreview data;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        spacing: 20,
        children: [
          _TopView(data: data),
          _Divider(),
          _BottomView(data: data),
          const Spacer(),
          _SubmitButton(data: data),
          const SizedBox(height: 24,),
        ],
      ),
    );
  }
}

class _TopView extends _Widget {
  const _TopView({ required super.data });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      spacing: 5,
      children: [
        Image.asset('assets/transfer_trans.png'),
        Text(
          'You are about to transfer',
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
                data.amount, 
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.text,
                  fontSize: 20,
                ),
              ),
              Text(
                data.coin,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.grey8F,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6)
          ),
          child: Text(
            'Debit Amount: 0.25USD',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const divider = Divider(
      color: AppColors.greyEE,
      thickness: 0.5,
    );
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        spacing: 5,
        children: [
          Expanded(child: divider),
          Text(
            'to', 
            style: TextStyle(
              fontSize: 14, 
              color: AppColors.grey8F
            ),
          ),
          Expanded(child: divider)
        ],
      ),
    );
  }
}

class _BottomView extends _Widget {
  const _BottomView({ required super.data });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        if (data.bank?.name != null)
          Text(
            '银行名称-可能没有', 
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.grey8F,
            ),
          ),
        if (data.user.name != null)
          Text(
            '用户名-可能没有', 
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.grey8F,
            ),
          ),
        if (!data.user.isKyced)
          Container(
            height: 32,
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.4)
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Not Verified',
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        Text(
          data.user.id, 
          style: const TextStyle(
            fontSize: 20,
            color: AppColors.text
          ),
        ),
      ],
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({ required this.data });
  final TransferPreview data;

  onSubmit(BuildContext context) async {
    final verifySuccess = await showPinCodeVerify(
      context,
      contentView: TransferPinCodeContentView(data: data),
    );
    if (verifySuccess == true) {
      showPaymentProcess(
        context: context, 
        accountId: data.user.id, 
        asyncPayment: () async {
          try {
            /// 模拟支付
            final result = await Future.delayed(const Duration(seconds: 3));
            return TransferPaymentResult.from(result);
          } catch (e) {
            return TransferPaymentResult(
              orderId: 'orderId', 
              status: PaymentStatus.failed
            );
          }
        }
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StateButton(
      label: 'Confirm', 
      state: ButtonState.enabled,
      onPressed: () => onSubmit(context),
    );
  }
}

abstract class _Widget extends StatelessWidget {
  const _Widget({ required this.data });
  final TransferPreview data;
}