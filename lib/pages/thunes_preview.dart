import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lanton/providers/locale.dart';

import '../i18n/strings.g.dart';
import '../utils/colors.dart';
import '../widgets/scaffold.dart';
import '../widgets/tiles.dart';
import '../widgets/wrappers.dart';

class ThunesPreviewPage extends ConsumerWidget {
  const ThunesPreviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          // padding: const EdgeInsets.fromLTRB(0, 24, 0, 0),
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
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '101.00 USD',
                            style: TextStyle(
                              color: Color(0xFF586EFF),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '李',
                            style: TextStyle(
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
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '101.00 USD',
                            style: TextStyle(
                              color: Color(0xFF59AA59),
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '张',
                            style: TextStyle(
                              color: Color(0xFF050505),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '12345678902342342',
                            style: TextStyle(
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
              _row('汇率', '7.1234'),
              _row('服务费', '-6.00 USD'),
              _row('总支付金额', '-122.00 USD'),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: _divider,
              ),
              _row('交易单号', '312312312312312312321'),
              _row('创建时间', '2022/12/12 12:00'),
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
                  // foregroundColor: AppColors.grey77,
                  // side: const BorderSide(color: AppColors.grey77),
                  // textStyle: const TextStyle(
                  //   fontSize: 16,
                  //   fontWeight: FontWeight.w500,
                  // ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                onPressed: () {},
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
  // double get _borderRadius => 12;
  // Color get _borderColor => AppColors.grey77;
  // Widget _label(String text) =>
  //     Text(text, style: const TextStyle(color: AppColors.grey77));
  // Widget get _spacing => const SizedBox(height: 24);
  Widget _row(String left, String right) => AppLeftRightRow(
    padding: const EdgeInsets.fromLTRB(16, 8, 24, 8),
    left: Text(
      left,
      style: const TextStyle(
        color: AppColors.grey77,
        fontWeight: FontWeight.w500,
      ),
    ),
    right: Text(
      right,
      style: const TextStyle(
        color: Color(0xFF050505),
        fontWeight: FontWeight.w500,
      ),
      textAlign: TextAlign.end,
    ),
  );
}
