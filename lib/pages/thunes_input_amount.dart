import 'package:decimal/decimal.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import '../common/text_input_formatters.dart';
import '../common/widgets/inputs.dart';
import '../i18n/strings.g.dart';
import '../models/thunes/client.dart';
import '../models/thunes/fields.dart';
import '../providers/apis.dart';
import '../providers/thunes.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../widgets/scaffolds.dart';

const _hintTextColor = Color(0xFFCCE4CC);
const _styleUp = TextStyle(
  color: Color(0xFF59AA59),
  fontSize: 30,
  fontWeight: FontWeight.bold,
);
const _styleDown = TextStyle(
  color: Colors.black,
  fontSize: 16,
  fontWeight: FontWeight.w500,
);
final _boxShadow = [
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.08),
    blurRadius: 4,
    offset: const Offset(0, 4),
  ),
];

class ThunesInputAmountPage extends ConsumerStatefulWidget {
  const ThunesInputAmountPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _ThunesInputAmountPageState();
}

class _ThunesInputAmountPageState extends ConsumerState<ThunesInputAmountPage> {
  final _balanceHiddenNotifier = ValueNotifier(true);

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(thunesBalanceProvider).value;
    final currencyConfig = ref
        .watch(thunesSelectedCurrencyConfigProvider)
        .value;
    final withdrawConfig = ref
        .watch(thunesSelectedWithdrawConfigProvider)
        .value;
    final rate = ref.watch(thunesRateProvider).value;
    final fee = ref.watch(thunesFeeProvider).value;
    final withdrawAmount = ref.watch(thunesWithdrawAmountProvider);
    final enabled =
        balance != null &&
        currencyConfig != null &&
        rate != null &&
        fee != null &&
        withdrawAmount.isNotEmpty;
    return ThunesAppScaffold(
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
          decoration: BoxDecoration(
            color: AppColors.lightPrimary,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 40, 16, 56),
            children: [
              Text(
                t.thunes.withdrawAmount,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: _boxShadow,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFieldInput(
                        inputProvider: thunesWithdrawAmountProvider,
                        inputFormatters: [
                          digitsLimitedDecimalTextInputFormatter(
                            10,
                            withdrawConfig?.importScale ?? 2,
                          ),
                        ],
                        style: const TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                        ),
                        hintText: t.finance.inputAmount,
                        hintStyle: const TextStyle(color: _hintTextColor),
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (value) =>
                            _amountValidator(value, withdrawConfig),
                      ),
                    ),
                    const DottedLine(
                      direction: Axis.vertical,
                      lineLength: 40,
                      dashLength: 2,
                      dashColor: Colors.black,
                      lineThickness: 2,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      ref.watch(thunesSelectedCurrencyCodeProvider)!,
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder(
                valueListenable: _balanceHiddenNotifier,
                builder: (_, isBalanceHidden, _) {
                  return InkWell(
                    onTap: () {
                      _balanceHiddenNotifier.value = !isBalanceHidden;
                    },
                    child: Row(
                      spacing: 8,
                      children: [
                        Text(t.thunes.balance),
                        Flexible(child: Text(
                          isBalanceHidden
                              ? '******'
                              : balance != null
                              ? '$balance $thunesFiatCurrencyCode'
                              : '-- $thunesFiatCurrencyCode',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        )),
                        SvgPicture.asset(
                          isBalanceHidden
                              ? 'assets/eye_closed.svg'
                              : 'assets/eye_opened.svg',
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(t.thunes.estimatedPayAmount),
                  Text(t.thunes.fee),
                ],
              ),
              const SizedBox(height: 16),
              IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: 10,
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(16),
                          ),
                          boxShadow: _boxShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                fee?.payAmount ?? '--',
                                style: _styleUp,
                              ),
                            ),
                            const Text(
                              thunesFiatCurrencyCode,
                              style: _styleDown,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(16),
                          ),
                          boxShadow: _boxShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Text(
                                fee?.feeAmount ?? '--',
                                style: _styleUp,
                              ),
                            ),
                            const Text(
                              thunesFiatCurrencyCode,
                              style: _styleDown,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: _boxShadow,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      t.thunes.rate,
                      style: const TextStyle(
                        color: AppColors.grey77,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Flexible(child: Text(
                      rate?.calculateRate ?? '--',
                      style: const TextStyle(
                        color: Color(0xFF59AA59),
                        fontWeight: FontWeight.w500,
                      ),
                    )),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                currencyConfig?.document ?? '',
                style: const TextStyle(color: AppColors.grey77),
              ),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox(
        width: double.infinity,
        child: ActionButton(
          text: t.thunes.confirmToTransfer,
          onPressed: enabled
              ? () async {
                  final creditInfo = ref.read(
                    thunesEditingFieldInfoProvider(ThunesFieldType.credit),
                  );
                  final beneficiaryInfo = ref.read(
                    thunesEditingFieldInfoProvider(ThunesFieldType.beneficiary),
                  );
                  final senderInfo = ref.read(
                    thunesEditingFieldInfoProvider(ThunesFieldType.sender),
                  );
                  try {
                    showLoading();
                    final withdraw = await ref.read(
                      thunesSelectedWithdrawConfigProvider.future,
                    );
                    if (withdraw == null) return;
                    final order = await ref.read(
                      apiThunesCreateOrderProvider(
                        creditInfo: creditInfo,
                        senderInfo: senderInfo,
                        beneficiaryInfo: beneficiaryInfo,
                        calculateRate: rate.calculateRate,
                        detailConfigCode: withdraw.detailConfigCode,
                        payAmount: fee.payAmount,
                        feeAmount: fee.feeAmount,
                        withdrawAmount: withdrawAmount,
                        withdrawCountryCode: withdraw.countryCode,
                        withdrawCountryName: withdraw.countryName,
                        withdrawCurrencyCode: withdraw.currencyCode,
                        withdrawWayId: withdraw.withdrawWayId,
                        withdrawWayName: withdraw.withdrawWayName,
                      ).future,
                    );
                    if (!context.mounted) return;
                    context.pushNamed(
                      AppRoute.thunesPayment.name,
                      extra: order,
                    );
                  } catch (e) {
                    showErrorToast(e);
                  } finally {
                    hideLoading();
                  }
                }
              : null,
        ),
      ),
    );
  }

  String? _amountValidator(String? input, ThunesWithdrawConfig? config) {
    if (input == null) return null;
    if (config == null) return null;
    final amount = Decimal.tryParse(input);
    if (amount == null) return t.error.input.invalidAmount;
    if (amount < Decimal.parse(config.withdrawMin)) {
      return t.error.input.minAmountAllowed(amount: config.withdrawMin);
    }
    if (amount > Decimal.parse(config.withdrawMax)) {
      return t.error.input.maxAmountAllowed(amount: config.withdrawMax);
    }
    return null;
  }
}
