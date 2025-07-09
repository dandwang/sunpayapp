import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/utils/constants.dart';

import '../i18n/strings.g.dart';
import '../utils/colors.dart';
import '../widgets/text.dart';

class CardsPage extends ConsumerWidget {
  const CardsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(t.card.self)),
      body: SafeArea(
        child: Container(
          alignment: const Alignment(0, -0.2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('$assetPath/no_card.png'),
              AppText(context.t.common.comingSoon, color: AppColors.text2),
            ],
          ),
        ),
      ),
    );
  }
}
