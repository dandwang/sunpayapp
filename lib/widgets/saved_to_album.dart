import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sunpay/models/order.dart';
import 'package:sunpay/utils/constants.dart';
import 'package:sunpay/widgets/sheets.dart';

import '../common/utils/text.dart';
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
