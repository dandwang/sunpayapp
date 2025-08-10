import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lanton/extensions/date_time.dart';

import '../i18n/strings.g.dart';
import '../models/payment.dart';
import '../models/thunes.dart';
import '../providers/apis.dart';
import '../providers/locale.dart';
import '../providers/thunes.dart';
import '../utils/colors.dart';
import '../utils/misc.dart';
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
    final rate =
        ref
            .watch(thunesRateProvider(match: ThunesWithdraw.chinaRmbUnionPay))
            .valueOrNull;
    final fee =
        ref
            .watch(thunesFeeProvider(match: ThunesWithdraw.chinaRmbUnionPay))
            .valueOrNull;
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${order.payAmount} ${ThunesWithdraw.fiatCurrencyCode}',
                            style: const TextStyle(
                              color: Color(0xFF586EFF),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            makeFullName(
                              ref.watch(thunesPayerFirstNameProvider),
                              ref.watch(thunesPayerLastNameProvider),
                            ),
                            style: const TextStyle(
                              color: Color(0xFF050505),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Stack(
                        children: [
                          Image.asset('assets/thunes_circle_pay.png'),
                          Positioned.fill(
                            child: Center(
                              child: Text(
                                t.thunes.circlePay,
                                style: paymentTextStyle,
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
                      Column(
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
                            makeFullName(
                              ref.watch(thunesPayeeFirstNameProvider),
                              ref.watch(thunesPayeeLastNameProvider),
                            ),
                            style: const TextStyle(
                              color: Color(0xFF050505),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ref.watch(thunesPayeeCreditCardNumberProvider),
                            style: const TextStyle(
                              color: Color(0xFF050505),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Stack(
                        children: [
                          Image.asset('assets/thunes_circle_receive.png'),
                          Positioned.fill(
                            child: Center(
                              child: Text(
                                t.thunes.circleReceive,
                                style: paymentTextStyle,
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
              DetailTile(t.thunes.rate, rate?.calculateRate ?? '--'),
              DetailTile(t.thunes.fee, '-${fee?.feeAmount ?? "--"} USD'),
              DetailTile(
                t.thunes.totalPaymentAmount,
                '-${fee?.payAmount ?? "--"} USD',
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: _divider,
              ),
              DetailTile(t.thunes.orderId, order.id),
              DetailTile(t.thunes.createdDate, order.createdDate.ymdhm),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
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
                onPressed: () {},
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
                  await showPaymentProcess(
                    context: context,
                    accountId: ref.read(thunesPayeeCreditCardNumberProvider)!,
                    asyncPayment: () async {
                      try {
                        // sign order
                        final signature = await ref.read(
                          apiClientSignProvider(
                            clientSign: order.clientSign,
                          ).future,
                        );
                        // pay order
                        await ref.read(
                          apiThunesPayOrderProvider(
                            orderId: order.id,
                            password: pinCode,
                            clientSign: signature,
                          ).future,
                        );
                        final save = ref.read(
                          thunesSaveToRecentContactsProvider,
                        );
                        if (save) {
                          final withdraw = await ref.read(
                            thunesWithdrawProvider(
                              match: ThunesWithdraw.chinaRmbUnionPay,
                            ).future,
                          );
                          if (withdraw != null) {
                            _saveToContacts(ref, withdraw);
                          }
                        }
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
                        showErrorToast(e);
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
      ),
    );
  }

  TextStyle get paymentTextStyle {
    final langCode = LocaleSettings.currentLocale.languageCode;
    return TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: langCode == SupportedLanguageCode.zh.name ? 34 : 18,
    );
  }

  Widget get _divider => Container(color: AppColors.lightPrimary, height: 10);

  Future<void> _saveToContacts(WidgetRef ref, ThunesWithdraw withdraw) async {
    final creditInfo = makeCreditInfo(ref);
    final payeeInfo = makePayeeInfo(ref);
    final payerInfo = makePayerInfo(ref);

    await ref.read(
      apiThunesAddContactProvider(
        creditInfo: creditInfo,
        receiverInfo: payeeInfo,
        payerInfo: payerInfo,
        withdrawCurrencyCode: withdraw.currencyCode,
        withdrawCountryCode: withdraw.countryCode,
        withdrawCountryName: withdraw.countryName,
        withdrawWayId: withdraw.withdrawWayId,
        withdrawWayName: withdraw.withdrawWayName,
      ).future,
    );
  }
}
