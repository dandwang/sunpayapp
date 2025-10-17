import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../extensions/text_style.dart';
import '../i18n/strings.g.dart';
import '../models/transfer.dart';
import '../pages/payment_process.dart';
import '../pages/pin_code_verify.dart';
import '../providers/pay_crypto.dart';
import '../providers/transfer.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../widgets/buttons.dart';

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
      appBar: AppBar(
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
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
          t.transfer.hintText,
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
        if (data.fees != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6)
            ),
            child: Text(
              '${t.transfer.debitAmount}: ${data.payAmount} ${data.coin}',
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
    final accountName = data.user.name;
    final bool isBakongWallet = data.mode == TransferMode.bakongWallet;
    return Column(
      spacing: 10,
      children: [
        if (isBakongWallet)
          Text(
            'Bakong Wallet', 
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.grey8F,
            ),
          ),
        if (data.bank?.name != null)
          Text(
            data.bank!.name, 
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.grey8F,
            ),
          ),
        if (accountName != null)
          Text(
            accountName, 
            style: const TextStyle().size(24).w500(),
          ),
        if (!data.user.isKyced)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.4)
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Text(
                    t.transfer.notVerified,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              )
            ],
          ),
        if (isBakongWallet)
          Text(
            '${data.user.mobileArea} ${data.user.mobileNo}', 
            style: const TextStyle(
              fontSize: 18,
              color: AppColors.text
            ),
          )
        else
          Text(
            data.user.accountId ?? data.user.id, 
            style: const TextStyle(
              fontSize: 18,
              color: AppColors.text
            ),
          ),
      ],
    );
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {
  const _SubmitButton({ required this.data });
  final TransferPreview data;

  void onSubmit(WidgetRef ref) async {
    switch (data.mode) {
      case TransferMode.lantonPay:
        onSubmitLantonPay(ref);
        break;
      case TransferMode.bakongBank:
        onSumbitBakongBank(ref);
        break;
      default:
        onSubmitBakongWallet(ref);
    }
  }

  void onSubmitLantonPay(WidgetRef ref) async {
    try {
      final options = {
        'amount': data.amount,
        'bizType': 'TRANSFER',
        'fee': data.fees,
        'payeeId': data.user.id,
        'remark': data.remark,
        'symbol': data.coin
      };
      ref.read(loadingProvider.notifier).set(true);
      var order = await ref.read(createTransferOrderProvider(options).future);
      ref.read(loadingProvider.notifier).set(false);
      final pinCode = await showPinCodeVerify(
        ref,
        contentView: TransferPinCodeContentView(data: data),
      );
      if (pinCode == null) {
        return;
      }
      showPaymentProcess(
        context: ref.context, 
        accountId: data.user.id, 
        asyncPayment: () async {
          String? orderId = order['transferCode'];
          try {
            order = {
              'clientSign': order['clientSign'],
              'payPassword': pinCode,
              'transferCode': order['transferCode']
            };
            final signature = await ref.read(payCryptoInstanceProvider.notifier).sign(order['clientSign']);
            order['clientSign'] = signature;
            await ref.read(payTransferOrderProvider(order).future);
            final result = await ref.read(getTransferOrderProvider(order['transferCode']).future);
            return result;
          } catch (e) {
            if (ref.context.mounted) {
              showErrorToast(e);
            }
            return TransferPaymentResult.failed(orderId ?? data.user.id);
          }
        }
      );
    } catch (e) {
      if (ref.context.mounted) {
        showErrorToast(e);
        ref.read(loadingProvider.notifier).set(false);
      }
    }
  }

  void onSumbitBakongBank(WidgetRef ref) async {
    try {
      final options = {
        'amount': data.amount,
        'fee': data.fees,
        'currency': data.coin,
        'receiverBankParticipantCode': data.bank!.id,
        'receiverBankName': data.bank!.name,
        'remark': data.remark,
        'receiverAccountId': data.user.id,
        'receiverAccountNo': data.user.id,
        'receiverUser': data.user.id,
        'receiverAccountName': data.user.id,
      };
      ref.read(loadingProvider.notifier).set(true);
      var order = await ref.read(createTransfer2BakongBankOrderProvider(options).future);
      ref.read(loadingProvider.notifier).set(false);
      final pinCode = await showPinCodeVerify(
        ref,
        contentView: TransferPinCodeContentView(data: data),
      );
      if (pinCode == null) {
        return;
      }
      showPaymentProcess(
        context: ref.context, 
        accountId: data.user.id, 
        asyncPayment: () async {
          String? orderId = order['bakongNo'];
          try {
            order = {
              'clientSign': order['clientSign'],
              'payPassword': pinCode,
              'bakongNo': order['bakongNo']
            };
            final signContent = await ref.read(payCryptoInstanceProvider.notifier).sign(order['clientSign']);
            order['clientSign'] = signContent;
            await ref.read(payTransfer2BakongOrderProvider(order).future);
            final result = await ref.read(getTransferOrderProvider(order['bakongNo']).future);
            return result;
          } catch (e) {
            if (ref.context.mounted) {
              showErrorToast(e);
            }
            return TransferPaymentResult.failed(orderId ?? data.user.id);
          }
        }
      );
    } catch (e) {
      if (ref.context.mounted) {
        showErrorToast(e);
        ref.read(loadingProvider.notifier).set(false);
      }
    }
  }

  void onSubmitBakongWallet(WidgetRef ref) async {
    try {
      final options = {
        'amount': data.amount,
        'remark': data.remark,
        'currency': data.coin,
        'receiverMobileArea': data.user.mobileArea,
        'receiverMobileNo': data.user.mobileNo,
        'receiverAccountName': data.user.name,
        'receiverAccountId': data.user.id,
        'receiverAccountNo': data.user.phone,
        'receiverUser': data.user.phone,
        'receiverBankName': data.user.bankName,
      };
      ref.read(loadingProvider.notifier).set(true);
      var order = await ref.read(createTransfer2BakongWalletOrderProvider(options).future);
      ref.read(loadingProvider.notifier).set(false);
      final pinCode = await showPinCodeVerify(
        ref,
        contentView: TransferPinCodeContentView(data: data),
      );
      if (pinCode == null) {
        return;
      }
      showPaymentProcess(
        context: ref.context, 
        accountId: data.user.name!, 
        asyncPayment: () async {
          String? orderId = order['bakongNo'];
          try {
            order = {
              'clientSign': order['clientSign'],
              'payPassword': pinCode,
              'bakongNo': orderId
            };
            final signature = await ref.read(payCryptoInstanceProvider.notifier).sign(order['clientSign']);
            order['clientSign'] = signature;
            await ref.read(payTransfer2BakongOrderProvider(order).future);
            final result = await ref.read(getTransferOrderProvider(orderId!).future);
            return result;
          } catch (e) {
            if (ref.context.mounted) {
              showErrorToast(e);
            }
            return TransferPaymentResult.failed(orderId ?? data.user.id);
          }
        }
      );
    } catch (e) {
      if (ref.context.mounted) {
        showErrorToast(e);
        ref.read(loadingProvider.notifier).set(false);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(loadingProvider);
    final state = loading ? ButtonState.loading : ButtonState.enabled;
    return StateButton(
      label: t.common.confirm, 
      state: state,
      onPressed: () => onSubmit(ref),
    );
  }
}

abstract class _Widget extends StatelessWidget {
  const _Widget({ required this.data });
  final TransferPreview data;
}

mixin _Providers {
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueClan.confirmLoading);
}