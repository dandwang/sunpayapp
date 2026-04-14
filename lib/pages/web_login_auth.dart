import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../i18n/strings.g.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../widgets/buttons.dart';
import '../providers/apis.dart';
import '/widgets/scaffolds.dart';

class WebLoginAuth extends ConsumerWidget {
  const WebLoginAuth({super.key, required this.code});
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final imageView = SvgPicture.asset('assets/batch_transfer_auth.svg');
    final textView = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        t.webLoginAuth.desc,
        style: textTheme.bodyLarge?.copyWith(fontSize: 18),
        textAlign: TextAlign.center,
      ),
    );

    final buttons = Column(
      spacing: 10,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        StateButton(
          label: t.sign.signin,
          state: ButtonState.enabled,
          onPressed: () async {
            showLoading();
            try {
              await ref.read(apiWebLoginProvider(code).future);
              if (!context.mounted) return;
              context.pop();
            } catch (e) {
              showErrorToast(e);
            } finally {
              hideLoading();
            }
          },
        ),
        TextButton(
          onPressed: () {
            context.pop();
          },
          child: Text(
            t.webLoginAuth.reject,
            style: textTheme.titleMedium?.copyWith(color: AppColors.greyBB),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );

    return AppScaffold(
      appBar: ScaffoldAppBar(title: Text(t.webLoginAuth.self)),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              flex: 5,
              child: Column(
                spacing: 10,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [imageView, textView],
              ),
            ),
            Flexible(flex: 5, child: buttons),
          ],
        ),
      ),
    );
  }
}
