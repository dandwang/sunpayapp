import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:lanton/models/kyc.dart';

import '../i18n/strings.g.dart';
import '../models/order.dart';
import '../models/qrcode.dart';
import '../models/user.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import 'sheets.dart';
import 'text.dart';

class AlbumBillDetail extends StatelessWidget {
  final IOrderDetailView bill;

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
              const AppText(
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
  final KycData? kycData;
  final String? symbol;
  final String amount;
  final String qrcode;
  final QrcodeInfo qrcodeInfo;

  const AlbumReceiveQrcode({
    super.key,
    required this.me,
    this.kycData,
    required this.symbol,
    required this.amount,
    required this.qrcode,
    required this.qrcodeInfo,
  });

  @override
  Widget build(BuildContext context) {
    final symbolAmountColor = symbol == null && amount.isEmpty
      ? null
      : AppColors.greyEE;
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
                SvgPicture.asset('assets/lanton_pay.svg'),
                const SizedBox(height: 36),
                AppText(t.receiveQrcode.slogon, size: AppFontSize.medium),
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
                      child: Stack(
                        children: [
                          BarcodeWidget(
                            barcode: Barcode.qrCode(),
                            data: qrcode,
                          ),
                          Positioned.fill(
                            child: Center(
                              child: CircleAvatar(
                                backgroundColor: Colors.white,
                                radius: 20,
                                child: Image.asset(
                                  'assets/receive_bakong_logo.png',
                                  width: 34,
                                  height: 34,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: symbolAmountColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: AppText(
                    amount.isNotEmpty ? '$amount $symbol' : (symbol ?? ''),
                    size: AppFontSize.large,
                    weight: AppFontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                FractionallySizedBox(
                  widthFactor: 0.4,
                  child: Text(
                    qrcodeInfo.isMerchant
                        ? qrcodeInfo.userName!
                        : kycData?.englishFullName ?? me.nickname,
                    style: makeTextStyle(
                      size: AppFontSize.large,
                      weight: AppFontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 2),
                AppText(
                  qrcodeInfo.isMerchant
                      ? '${t.bill.merchantId}: ${me.displayedAccount}'
                      : me.displayedAccount,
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
              const AppText('Member of', fontSize: 9),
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
