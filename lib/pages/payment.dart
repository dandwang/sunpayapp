import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/models/otc.dart';
import 'package:sunpay/providers/apis.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n/strings.g.dart';
import '../models/payment.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';
import '../utils/routes.dart';
import 'payment_process.dart';
import 'pin_code_verify.dart';

class PaymentPage extends ConsumerStatefulWidget {
  final String orderId;
  final String symbol;
  final String amount;
  final String to;
  final String callbackRoute;

  const PaymentPage({
    super.key,
    required this.orderId,
    required this.symbol,
    required this.amount,
    required this.to,
    required this.callbackRoute,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('支付')),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Image.asset('$assetPath/transfer_trans.png'),
              const SizedBox(height: 12),
              Text(t.transfer.hintText),
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  text: widget.amount,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                  children: [
                    const WidgetSpan(child: SizedBox(width: 4)),
                    TextSpan(
                      text: widget.symbol,
                      style: const TextStyle(
                        color: AppColors.text2,
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              // const SizedBox(height: 24),
              // const Row(
              //   children: [
              //     Expanded(child: AppDivider()),
              //     Text(
              //       'to',
              //       style: TextStyle(
              //         color: AppColors.text2,
              //         fontSize: 14,
              //         fontWeight: FontWeight.normal,
              //       ),
              //     ),
              //     Expanded(child: AppDivider()),
              //   ],
              // ),
              // const SizedBox(height: 24),
              // Text(
              //   widget.to,
              //   style: const TextStyle(
              //     fontSize: 18,
              //     fontWeight: FontWeight.w500,
              //   ),
              // ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ActionButton(
                  text: t.common.confirm,
                  onPressed: () async {
                    await _submit();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    try {
      final pinCode = await showPinCodeVerify(
        context,
        contentView: OtcPinCodeContentView(
          symbol: widget.symbol,
          amount: widget.amount,
        ),
      );
      if (pinCode == null) return;
      showLoading();
      await showPaymentProcess(
        context: context,
        accountId: widget.to,
        asyncPayment: () async {
          try {
            // create order
            final order = await ref.read(
              apiConfirmOtcOrderProvider(orderId: widget.orderId).future,
            );
            // sign order
            final signature = await ref.read(
              apiClientSignProvider(clientSign: order.clientSign).future,
            );
            // pay order
            await ref.read(
              apiPayOtcOrderProvider(
                orderId: widget.orderId,
                symbol: order.symbol,
                amount: order.amount,
                bizType: order.bizType,
                password: pinCode,
                clientSign: signature,
              ).future,
            );
            final callbackUri = Uri(
              scheme: paipayUrlScheme,
              path: AppRoutePathParameter.responsePay.name,
              queryParameters: {
                AppRouteQueryParameter.orderId.name: order.id,
                AppRouteQueryParameter.callbackRoute.name: widget.callbackRoute,
              },
            );
            logger.i('SunPay launch: $callbackUri');
            launchUrl(callbackUri);
            // payment succeeded
            return OtcPaymentResult(
              orderId: widget.orderId,
              status: PaymentStatus.succeed,
              symbol: widget.symbol,
              amount: widget.amount,
            );
          } catch (e) {
            showErrorToast(e);
            return OtcPaymentResult(
              orderId: widget.orderId,
              status: PaymentStatus.failed,
              symbol: widget.symbol,
              amount: widget.amount,
            );
          }
        },
      );
    } catch (e) {
      showErrorToast(e);
    } finally {
      hideLoading();
    }
  }
}
