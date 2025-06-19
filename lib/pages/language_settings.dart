import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/utils/constants.dart';

import '../providers/locale.dart';
import '../utils/colors.dart';
import '../i18n/strings.g.dart';
import '../widgets/tiles.dart';
import '../widgets/wrappers.dart';

class LanguageSettingsPage extends ConsumerWidget {
  const LanguageSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    final titleStyle = Theme.of(context).textTheme.bodyLarge;
    final subtitleStyle = Theme.of(
      context,
    ).textTheme.bodySmall!.copyWith(color: AppColors.text2);
    return Scaffold(
      appBar: AppBar(title: Text(t.languageSettings.self)),
      body: ListView(
        shrinkWrap: true,
        children: [
          const SizedBox(height: 16),
          _boxWrapper(
            child: AppListTile(
              titleText: t.languageSettings.system,
              trailing:
                  language == null
                      ? Image.asset('$assetPath/checked.png')
                      : const SizedBox.shrink(),
              onTap: () {
                ref.read(languageProvider.notifier).set(null);
              },
            ),
          ),
          const SizedBox(height: 20),
          _boxWrapper(
            child: Column(
              children: [
                ListTile(
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('简体中文', style: titleStyle),
                      Text(t.languageSettings.zh, style: subtitleStyle),
                    ],
                  ),
                  trailing:
                      language == 'zh'
                          ? Image.asset('$assetPath/checked.png')
                          : const SizedBox.shrink(),
                  onTap: () {
                    ref.read(languageProvider.notifier).set('zh');
                  },
                ),
                _divider,
                ListTile(
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('English', style: titleStyle),
                      Text(t.languageSettings.en, style: subtitleStyle),
                    ],
                  ),
                  trailing:
                      language == 'en'
                          ? Image.asset('$assetPath/checked.png')
                          : const SizedBox.shrink(),
                  onTap: () {
                    ref.read(languageProvider.notifier).set('en');
                  },
                ),
                _divider,
                ListTile(
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ខ្មែរ', style: titleStyle),
                      Text(t.languageSettings.km, style: subtitleStyle),
                    ],
                  ),
                  trailing:
                      language == 'km'
                          ? Image.asset('$assetPath/checked.png')
                          : const SizedBox.shrink(),
                  onTap: () {
                    ref.read(languageProvider.notifier).set('km');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _boxWrapper({required Widget child}) => BoxWrapper(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    child: child,
  );

  Widget get _divider =>
      const AppDivider(margin: EdgeInsets.symmetric(horizontal: 16));
}
