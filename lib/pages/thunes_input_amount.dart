import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import '../common/utils/formatters.dart';
import '../i18n/strings.g.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../widgets/inputs.dart';
import '../widgets/scaffold.dart';

InputProvider get _amountProvider =>
    inputProvider(InputClan.thunesPayeeFirstName);

class ThunesInputAmountPage extends ConsumerWidget {
  final _balanceHiddenNotifier = ValueNotifier(true);

  ThunesInputAmountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(_amountProvider);
    const hintTextColor = Color(0xFFCCE4CC);
    const styleUp = TextStyle(
      color: Color(0xFF59AA59),
      fontSize: 30,
      fontWeight: FontWeight.bold,
    );
    const styleDown = TextStyle(
      color: Colors.black,
      fontSize: 16,
      fontWeight: FontWeight.w500,
    );
    const boxShadow = [
      BoxShadow(color: hintTextColor, blurRadius: 4, offset: Offset(0, 4)),
    ];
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
            color: AppColors.lightPrimary,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 40, 16, 56),
            children: [
              const Text('转账金额', style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: boxShadow,
                ),
                child: Row(
                  children: [
                    Image.asset('assets/flag_cn.png'),
                    Expanded(
                      child: InputText(
                        inputProvider: _amountProvider,
                        inputFormatters: [decimalTextInputFormatter],
                        style: const TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                        ),
                        hintText: t.finance.inputAmount,
                        hintStyle: const TextStyle(color: hintTextColor),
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
                    const Text(
                      'CNY',
                      style: TextStyle(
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
                        const Text('账户余额'),
                        Text(
                          isBalanceHidden ? '******' : '123 USD',
                          style: const TextStyle(
                            color: Color(0xFF8DC666),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [Text('预计支付总额'), Text('服务费')],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 10,
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(16),
                        ),
                        boxShadow: boxShadow,
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('0.00', style: styleUp),
                          Text('USD', style: styleDown),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.horizontal(
                          right: Radius.circular(16),
                        ),
                        boxShadow: boxShadow,
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('0.00', style: styleUp),
                          Text('USD', style: styleDown),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: boxShadow,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '汇率',
                      style: TextStyle(
                        color: AppColors.grey77,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '7.213456',
                      style: TextStyle(
                        color: Color(0xFF59AA59),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('说明', style: TextStyle(color: AppColors.grey77)),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        width: double.infinity,
        child: ActionButton(
          text: t.thunes.confirmToTransfer,
          onPressed: () {
            context.pushNamed(AppRoute.thunesPreview.name);
          },
        ),
      ),
    );
  }
}
