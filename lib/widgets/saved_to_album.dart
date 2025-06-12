import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sunpay/models/order.dart';
import 'package:sunpay/utils/constants.dart';
import 'package:sunpay/widgets/sheets.dart';

import '../common/utils/text.dart';
import '../i18n/strings.g.dart';
import '../models/user.dart';
import '../utils/colors.dart';

class AlbumBillDetail extends StatelessWidget {
  final OrderDetailInterface bill;

  const AlbumBillDetail({super.key, required this.bill});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                child: SvgPicture.asset(
                  'assets/logo.svg',
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              makeText(
                appName,
                color: Colors.white,
                size: AppFontSize.large,
                weight: AppFontWeight.bold,
              ),
            ],
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: BillDetailSheet(
                bill: bill,
                showBar: false,
                showButtons: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AlbumReceiveQrcode extends StatelessWidget {
  final User me;
  final String symbol;
  final String amount;
  final String uri;

  const AlbumReceiveQrcode({
    super.key,
    required this.me,
    required this.symbol,
    required this.amount,
    required this.uri,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/receive_download_background.png'),
              fit: BoxFit.fill,
            ),
          ),
          child: AspectRatio(
            aspectRatio: 5 / 7,
            child: Column(
              children: [
                const SizedBox(height: 56),
                SvgPicture.asset('assets/sunpay.svg'),
                const SizedBox(height: 36),
                makeText(t.receiveQrcode.slogon, size: AppFontSize.medium),
                const SizedBox(height: 16),
                FractionallySizedBox(
                  widthFactor: 0.5,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(
                            'assets/receive_download_focus.png',
                          ),
                          fit: BoxFit.fill,
                        ),
                      ),
                      child: BarcodeWidget(
                        barcode: Barcode.qrCode(),
                        data: 'data',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.greyEE,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: makeText(
                    amount.isNotEmpty ? '$amount $symbol' : symbol,
                    size: AppFontSize.large,
                    weight: AppFontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                FractionallySizedBox(
                  widthFactor: 0.4,
                  child: Text(
                    me.nickname,
                    style: makeTextStyle(
                      size: AppFontSize.large,
                      weight: AppFontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 2),
                makeText(
                  me.account ?? User.noAccount,
                  color: AppColors.text2,
                  fontSize: 10,
                  weight: AppFontWeight.bold,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 36,
          bottom: 44,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              makeText('Member of', fontSize: 9),
              const SizedBox(height: 6),
              SvgPicture.asset(
                'assets/khqr.svg',
                colorFilter: const ColorFilter.mode(
                  AppColors.red,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
