import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sunpay/i18n/strings.g.dart';
import 'package:sunpay/providers/apis.dart';
import 'package:sunpay/providers/locale.dart';
import 'package:sunpay/utils/colors.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/utils/sheets.dart';
import 'package:sunpay/widgets/sheets.dart';

mixin SignMixin {
  Widget get contactUsButton => const _ContactUsButton();
  Widget get languageButton => const _LanguageButton();
  Widget buildVisibleButton({
    required bool visible,
    VoidCallback? onPressed
  }) => _VisibleButton(visible: visible, onPressed: onPressed,);
}

class _ContactUsButton extends ConsumerWidget {
  const _ContactUsButton();

  onTap(WidgetRef ref) async {
    try {
      final customers = await ref.read(apiGetCustomerServicesProvider.future);
      showSheet(
        ref.context, 
        builder: (_) => const ContactUsSheet()
      );
    } catch (e) {
      showToast('$e') ;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    return CupertinoButton(
      onPressed: () => onTap(ref),
      padding: const EdgeInsets.only(left: 15),
      child: Row(
        spacing: 5,
        children: [
          Image.asset('assets/contact_us.png'),
          Text(context.t.common.contactUs, style: textStyle),
        ],
      ),
    );
  }
}

class _LanguageButton extends ConsumerWidget {
  const _LanguageButton();

  onLanguagePick(BuildContext context) {
    showSheet(
      context, 
      builder: (_) => const LanguageSheet()
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    /// Use ref.read, because this widget will be rebuilt while language changed.
    final locale = ref.watch(localeProvider);
    final language = ref.read(languageProvider) ?? locale.asData?.value.languageCode;
    final languageText = switch (language) {
      'zh' => t.languageSettings.zh,
      'km' => t.languageSettings.km,
      _ => t.languageSettings.en,
    };
    return CupertinoButton(
      onPressed: () => onLanguagePick(context),
      child: Row(
        children: [
          Image.asset('assets/earth.png'),
          const SizedBox(width: 5,),
          Text(
            languageText,
            style: textStyle?.copyWith(color: AppColors.grey8F),
          ),
          const Icon(Icons.arrow_drop_down, size: 18, color: AppColors.grey8F),
        ],
      ),
    );
  }
}

class _VisibleButton extends StatelessWidget {
  const _VisibleButton({
    required this.visible,
    this.onPressed
  });
  final bool visible;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final assetName = visible ? 'eye_opened.svg' : 'eye_closed.svg';
    return IconButton(
      onPressed: onPressed,
      icon: SvgPicture.asset('assets/$assetName')
    );
  }
}