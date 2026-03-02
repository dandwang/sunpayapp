import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lanton/extensions/text_style.dart';

import '../extensions/date_time.dart';
import '../i18n/strings.g.dart';
import '../models/payment.dart';
import '../models/thunes/client.dart';
import '../models/thunes/fields.dart';
import '../providers/apis.dart';
import '../providers/locale.dart';
import '../providers/pay_crypto.dart';
import '../providers/thunes.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../widgets/scaffold.dart';
import '../widgets/tiles.dart';
import '../widgets/wrappers.dart';
import 'payment_process.dart';
import 'pin_code_verify.dart';

class ThunesPaymentPage extends ConsumerWidget {
  final ThunesResponsedOrder order;

  const ThunesPaymentPage({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final credit = ref.watch(thunesEditingCreditProvider);
    final beneficiary = ref.watch(thunesEditingBeneficiaryProvider);
    final sender = ref.watch(thunesEditingSenderProvider);
    final recipient = credit.recipient;

    var paymentTextStyle_ = paymentTextStyle;
    final fontHeight = estimateFontHeight(context, paymentTextStyle_.fontSize!);
    paymentTextStyle_ = paymentTextStyle_.copyWith(height: fontHeight);

    final textScaler = MediaQuery.of(context).textScaler;
    final scale = textScaler.scale(paymentTextStyle_.fontSize!) / paymentTextStyle_.fontSize!;
    final paymentIconSize = 59.0 * sqrt(scale);

    return AppScaffold(
      appBar: AppBar(
        title: Text(
          t.thunes.detail,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: SafeArea(
        bottom: false,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: BoxWrapper(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  borderRadius: 16,
                  borderColor: const Color(0xFF586EFF),
                  borderWidth: 2,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${order.payAmount} $thunesFiatCurrencyCode',
                            style: const TextStyle(
                              color: Color(0xFF586EFF),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            sender.fullName,
                            style: const TextStyle(
                              color: Color(0xFF050505),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      )),
                      Stack(
                        children: [
                          Image.asset(
                            'assets/thunes_circle_pay.png',
                            width: paymentIconSize,
                            height: paymentIconSize,
                            fit: BoxFit.fill,
                          ),
                          Positioned.fill(
                            child: Center(
                              child: Text(
                                t.thunes.circlePay,
                                style: paymentTextStyle_,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Center(child: Image.asset('assets/down_to.png')),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: BoxWrapper(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  borderRadius: 16,
                  borderColor: const Color(0xFF59AA59),
                  borderWidth: 2,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${order.withdrawAmount} ${order.withdrawCurrencyCode}',
                            style: const TextStyle(
                              color: Color(0xFF59AA59),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            beneficiary.fullName,
                            style: const TextStyle(
                              color: Color(0xFF050505),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            recipient!,
                            style: const TextStyle(
                              color: Color(0xFF050505),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      )),
                      Stack(
                        children: [
                          Image.asset(
                            'assets/thunes_circle_receive.png',
                            width: paymentIconSize,
                            height: paymentIconSize,
                            fit: BoxFit.fill,
                          ),
                          Positioned.fill(
                            child: Center(
                              child: Text(
                                t.thunes.circleReceive,
                                style: paymentTextStyle_,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _tile(t.thunes.rate, order.calculateRate),
              _tile(
                t.thunes.fee,
                '-${order.feeAmount} $thunesFiatCurrencyCode',
              ),
              _tile(
                t.thunes.totalPaymentAmount,
                '-${order.payAmount} $thunesFiatCurrencyCode',
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: _divider,
              ),
              _tile(t.thunes.orderId, order.id),
              _tile(t.thunes.createdDate, order.createdDate.ymdhm),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        width: double.infinity,
        child: Row(
          spacing: 16,
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.grey77,
                  side: const BorderSide(color: AppColors.grey77),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(t.common.cancel),
              ),
            ),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                onPressed: () async {
                  final pinCode = await showPinCodeVerify(ref);
                  if (pinCode == null) return;
                  if (!context.mounted) return;
                  await showPaymentProcess(
                    context: context,
                    accountId: recipient,
                    asyncPayment: () async {
                      try {
                        // sign order
                        final signature = await ref
                            .read(payCryptoInstanceProvider.notifier)
                            .sign(order.clientSign);
                        // pay order
                        await ref.read(
                          apiThunesPayOrderProvider(
                            orderId: order.id,
                            password: pinCode,
                            clientSign: signature,
                          ).future,
                        );
                        _saveToContacts(ref);
                        return ThunesTransferResult(
                          orderId: order.id,
                          status: PaymentStatus.succeed,
                          withdrawAmount: order.withdrawAmount,
                          withdrawCurrencyCode: order.withdrawCurrencyCode,
                          payAmount: order.payAmount,
                          feeAmount: order.feeAmount,
                          rate: order.calculateRate,
                        );
                      } catch (e) {
                        if (ref.context.mounted) {
                          showErrorToast(e);
                        }
                        return ThunesTransferResult.failed(order.id);
                      }
                    },
                  );
                },
                child: Text(t.common.pay),
              ),
            ),
          ],
        ),
      )),
    );
  }

  TextStyle get paymentTextStyle {
    final langCode = LocaleSettings.currentLocale.languageCode;
    return TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: langCode == SupportedLanguage.zh.name ? 34 : 18,
    );
  }

  Widget _tile(String left, String right) =>
      DetailTile(left, right, dense: true);
  Widget get _divider => Container(color: AppColors.lightPrimary, height: 10);

  Future<void> _saveToContacts(WidgetRef ref) async {
    final shouldSave = ref.read(thunesSaveToContactsProvider);
    if (!shouldSave) return;
    final withdraw = ref.read(thunesSelectedWithdrawConfigProvider).value;
    if (withdraw == null) return;
    final creditInfo = ref.read(
      thunesEditingFieldInfoProvider(ThunesFieldType.credit),
    );
    final beneficiaryInfo = ref.read(
      thunesEditingFieldInfoProvider(ThunesFieldType.beneficiary),
    );
    final senderInfo = ref.read(
      thunesEditingFieldInfoProvider(ThunesFieldType.sender),
    );
    final selectedContact = ref.read(thunesSelectedContactProvider);
    await ref.read(
      apiThunesUpdateTemplateProvider(
        id: selectedContact?.id,
        creditInfo: creditInfo,
        beneficiaryInfo: beneficiaryInfo,
        senderInfo: senderInfo,
        withdrawCurrencyCode: withdraw.currencyCode,
        withdrawCountryCode: withdraw.countryCode,
        withdrawCountryName: withdraw.countryName,
        withdrawWayId: withdraw.withdrawWayId,
        withdrawWayName: withdraw.withdrawWayName,
      ).future,
    );
  }
}
