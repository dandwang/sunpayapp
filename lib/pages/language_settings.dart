import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../common/extensions/iterable.dart';
import '../i18n/strings.g.dart';
import '../providers/locale.dart';
import '../utils/colors.dart';
import '../widgets/tiles.dart';
import '../widgets/wrappers.dart';
import '/widgets/scaffolds.dart';

class LanguageSettingsPage extends ConsumerWidget {
  const LanguageSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    return AppScaffold(
      appBar: ScaffoldAppBar(title: Text(t.languageSettings.self)),
      body: ListView(
        shrinkWrap: true,
        children: [
          const SizedBox(height: 16),
          _boxWrapper(
            child: AppListTile(
              titleText: t.languageSettings.system,
              trailing:
                  language == null
                      ? Image.asset('assets/checked.png')
                      : const SizedBox.shrink(),
              onTap: () {
                ref.read(languageProvider.notifier).set(null);
              },
            ),
          ),
          const SizedBox(height: 20),
          _boxWrapper(child: Column(children: _languageTiles(context, ref))),
        ],
      ),
    );
  }

  List<Widget> _languageTiles(BuildContext context, WidgetRef ref) =>
      List.generate(
        SupportedLanguage.values.length,
        (i) => _languageTile(context, ref, SupportedLanguage.values[i]),
      ).joinAny(_divider).toList();

  Widget _languageTile(
    BuildContext context,
    WidgetRef ref,
    SupportedLanguage lang,
  ) {
    final selectedLanguage = ref.watch(languageProvider);
    final titleStyle = Theme.of(context).textTheme.bodyLarge;
    final subtitleStyle = Theme.of(
      context,
    ).textTheme.bodySmall!.copyWith(color: AppColors.grey77);
    return ListTile(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(lang.nativeDisplayName, style: titleStyle),
          Text(lang.localizedDisplayName, style: subtitleStyle),
        ],
      ),
      trailing:
          selectedLanguage == lang.name
              ? Image.asset('assets/checked.png')
              : const SizedBox.shrink(),
      onTap: () {
        ref.read(languageProvider.notifier).set(lang.name);
      },
    );
  }

  Widget _boxWrapper({required Widget child}) => BoxWrapper(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    child: child,
  );

  Widget get _divider =>
      const AppDivider(margin: EdgeInsets.symmetric(horizontal: 16));
}
