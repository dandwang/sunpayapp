import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/me.dart';
import '../utils/colors.dart';
import '../utils/dialogs.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../widgets/text.dart';
import 'verify_phone_number.dart';
import '/widgets/scaffolds.dart';

class PhoneNumberPage extends ConsumerWidget {
  final _showPlainPhoneNumberNotifier = ValueNotifier(false);

  PhoneNumberPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).value;
    final bakongLinkAccountInfo = ref.watch(apiBakongLinkAccountInfoProvider);
    return AppScaffold(
      appBar: ScaffoldAppBar(title: Text(t.phone.self)),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: .spaceBetween,
          children: [
            Expanded(
              child: ListView(
                shrinkWrap: true,
                children: [
                  const SizedBox(height: 60),
                  Text(
                    t.phone.bound,
                    style: makeTextStyle(color: AppColors.text2),
                    textAlign: TextAlign.center,
                  ),
                  ValueListenableBuilder(
                    valueListenable: _showPlainPhoneNumberNotifier,
                    builder: (_, showPlainPhoneNumber, _) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            showPlainPhoneNumber
                                ? me?.countryPhoneNumber ?? ''
                                : me?.desensitizedPhoneNumber ?? '',
                          ),
                          IconButton(
                            onPressed: () {
                              _showPlainPhoneNumberNotifier.value =
                                  !_showPlainPhoneNumberNotifier.value;
                            },
                            icon: SvgPicture.asset(
                              showPlainPhoneNumber
                                  ? 'assets/eye_opened.svg'
                                  : 'assets/eye_closed.svg',
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 100),
                  ActionButton(
                    text: t.phone.change,
                    onPressed: () async {
                      if (bakongLinkAccountInfo.value?.linkStatus == true) {
                        await showAppDialog(
                          dissmissible: false,
                          closable: false,
                          isFilledButton: true,
                          titleText: t.common.tips,
                          contentText: t.phone.bakongTips,
                        );
                      }

                      if (!context.mounted) return;
                      context.pushNamed(
                        AppRoute.verifyPhoneNumber.name,
                        extra:
                            VerifyPhoneNumberReason
                                .changePhoneNumberVerifyOldPhoneNumber,
                      );
                    },
                  ),
                ],
              ),
            ),
            if (bakongLinkAccountInfo.value?.linkStatus == true) Container(
              margin: const .symmetric(horizontal: 15, vertical: 24),
              padding: const .symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                borderRadius: .circular(8),
                color: AppColors.orange98.withAlpha(23),
              ),
              child: Text(t.phone.bakongTips, style: const .new(color: AppColors.orange28, fontSize: 14, fontWeight: .w400)),
            )
          ],
        ),
      ),
    );
  }
}
