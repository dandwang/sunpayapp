import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/pay_crypto.dart';
import '../i18n/strings.g.dart';
import '../models/otc.dart';
import '../models/payment.dart';
import '../providers/apis.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../widgets/buttons.dart';
import '../widgets/tiles.dart';
import 'payment_process.dart';
import 'pin_code_verify.dart';
import '/widgets/scaffolds.dart';

class PaymentPage extends ConsumerStatefulWidget {
  final String orderId;
  final String symbol;
  final String amount;
  final String to;
  final String? callbackLaunchUrl;
  final String? callerAppScheme;

  const PaymentPage({
    super.key,
    required this.orderId,
    required this.symbol,
    required this.amount,
    required this.to,
    this.callbackLaunchUrl,
    this.callerAppScheme,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: ScaffoldAppBar(title: Text(t.common.pay)),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Image.asset('assets/transfer_trans.png'),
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
              if (widget.to.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Row(
                  children: [
                    Expanded(child: AppDivider()),
                    Text(
                      'To',
                      style: TextStyle(
                        color: AppColors.text2,
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                    Expanded(child: AppDivider()),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  widget.to,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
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
    final contentView = OtcPinCodeContentView(
      symbol: widget.symbol,
      amount: widget.amount,
    );
    final pinCode = await showPinCodeVerify(ref, contentView: contentView);
    if (pinCode == null) return;
    if (!mounted) return;
    await showPaymentProcess(
      context: context,
      accountId: widget.to,
      asyncPayment: () async {
        try {
          // create order
          final order = await ref.read(
            apiConfirmExternalOrderProvider(orderId: widget.orderId).future,
          );
          // sign order
          final signature = await ref
              .read(payCryptoInstanceProvider.notifier)
              .sign(order.clientSign);
          // pay order
          await ref.read(
            apiPayExternalOrderProvider(
              orderId: widget.orderId,
              symbol: order.symbol,
              amount: order.amount,
              bizType: order.bizType,
              password: pinCode,
              clientSign: signature,
            ).future,
          );
          // payment succeeded
          return OtcPaymentResult(
            orderId: widget.orderId,
            status: PaymentStatus.succeed,
            symbol: widget.symbol,
            amount: widget.amount,
            callbackLaunchUrl: widget.callbackLaunchUrl,
            callerAppScheme: widget.callerAppScheme,
          );
        } catch (e) {
          if (ref.context.mounted) {
            showErrorToast(e);
          }
          return OtcPaymentResult(
            orderId: widget.orderId,
            status: PaymentStatus.failed,
            symbol: widget.symbol,
            amount: widget.amount,
            callbackLaunchUrl: widget.callbackLaunchUrl,
            callerAppScheme: widget.callerAppScheme,
          );
        }
      },
    );
  }
}
