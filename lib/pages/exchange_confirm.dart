import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/models/exchange.dart';
import 'package:sunpay/models/payment.dart';
import 'package:sunpay/pages/payment_process.dart';
import 'package:sunpay/pages/pin_code_verify.dart';
import 'package:sunpay/providers/exchange.dart';
import 'package:sunpay/providers/pay_crypto.dart';
import 'package:sunpay/providers/values.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/utils/pay_crypto.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/buttons.dart';

class ExchangeConfirmPage extends StatelessWidget {
  const ExchangeConfirmPage({ super.key, required this.data, });
  final ExchangePreview data;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _TopView(data: data),
          const Spacer(),
          _SubmitButton(data),
          const SizedBox(height: 24,),
        ],
      ),
    );
  }
}

class _TopView extends StatelessWidget {
  const _TopView({ required this.data });
  final ExchangePreview data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      spacing: 5,
      children: [
        Image.asset('assets/exchange_confirm.png'),
        Text(
          '你正在进行外汇兑换',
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
                '付款 ${data.outAmount}', 
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.text,
                  fontSize: 20,
                ),
              ),
              Text(
                data.outCoin,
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
                '获得: ${data.inAmount}', 
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontSize: 20,
                ),
              ),
              Text(
                data.inCoin,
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

class _SubmitButton extends ConsumerWidget with _Providers {
  const _SubmitButton(this.data);
  final ExchangePreview data;

  onSubmit(WidgetRef ref) async {
    try {
      final options = {
        'acceptAmount': data.outAmount,
        'acceptSymbol': data.outCoin,
        'bizNo': data.bizNo,
        'cashAmount': data.inAmount,
        'cashSymbol': data.inCoin,
        'displayExchangeRate': data.displayRate,
        'exchangeRate': data.rate,
        'out': false
      };
      ref.read(loadingProvider.notifier).set(true);
      var order = await ref.read(createExchangeOrderProvider(options).future);
      ref.read(loadingProvider.notifier).set(false);
      final pinCode = await showPinCodeVerify(ref.context,);
      if (pinCode == null) {
        return;
      }
      final hintText = '${data.outCoin} - ${data.inCoin}';
      showPaymentProcess(
        context: ref.context, 
        accountId: hintText, 
        asyncPayment: () async {
          String? orderId = order['bizNo'];
          try {
            order = {
              'clientSign': order['clientSign'],
              'password': pinCode,
              'bizNo': order['bizNo']
            };
            final cryptoObj = PayCrypto();
            await ref.read(guardSafeProvider(cryptoObj).future);
            order['clientSign'] = cryptoObj.sign(order['clientSign']);
            await ref.read(payExchangeOrderProvider(order).future);
            final detail = await ref.read(getExchangeOrderProvider(order['bizNo']).future);
            return detail;
          } catch (e) {
            showErrorToast('$e');
            return ExchangePaymentResult.failed(orderId ?? hintText);
          }
        }
      );
    } catch (e) {
      showErrorToast('$e');
      ref.read(loadingProvider.notifier).set(false);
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

mixin _Providers {
  BoolValueProvider get loadingProvider => boolValueProvider(BoolValueClan.exchangeLoading);
}