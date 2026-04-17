import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lanton/providers/dio.dart';

import '/providers/values.dart';
import '/widgets/buttons.dart';
import '/widgets/scaffolds.dart';
import '/utils/colors.dart';
import '/modules/theme/providers.dart';
import '/i18n/strings.g.dart';
import '/providers/shared_preferences.dart';
import '/utils/overlays.dart';
import '/providers/apis.dart';
import '/modules/theme/models.dart';
import '/widgets/views.dart';

class ThemesPage extends ConsumerWidget {
  const ThemesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(appThemeProvider);
    final themes = ref.watch(apiGetAvailableThemesProvider);

    final isDefaultTheme = theme.code == null;
    final beginBackgroundColor = switch (isDefaultTheme) {
      true => AppColors.primary,
      _ => null,
    };
    final endBackgroundColor = switch(isDefaultTheme) {
      true => AppColors.lightPrimary,
      _ => null,
    };

    final body = switch (themes) {
      AsyncValue(isLoading: true) => const Center(
        child: CupertinoActivityIndicator(),
      ),
      AsyncData(:final value) => Builder(
        builder: (_) {
          final items = [AppThemeItem.system, ...value];
          var initIndex = items
              .indexWhere((e) => e.code == theme.code)
              .clamp(0, items.length);
          final indexProvider = objectValueProvider(
            .theme,
            initValue: initIndex,
          );
          return Column(
            children: [
              Expanded(
                child: _ThemeListView(
                  items: items,
                  selectedIndexProvider: indexProvider,
                ),
              ),
              _SubmitButton(
                themes: items,
                selectedIndexProvider: indexProvider,
              ),
            ],
          );
        },
      ),
      AsyncValue(:final error) => Center(
        child: ErrorView(
          error: '$error',
          onPressed: () {
            ref.invalidate(apiGetAvailableThemesProvider);
          },
        ),
      ),
    };

    return AppScaffold(
      beginBackgroundColor: beginBackgroundColor,
      endBackgroundColor: endBackgroundColor,
      appBar: ScaffoldAppBar(title: Text(t.themes.self)),
      body: body
    );
  }
}

class _ThemeListView extends ConsumerWidget {
  const _ThemeListView({
    required this.items,
    required this.selectedIndexProvider,
  });
  final List<AppThemeItem> items;
  final ObjectValueProvider<int> selectedIndexProvider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedIndexProvider);
    return ListView.separated(
      itemCount: items.length,
      itemBuilder: (_, index) {
        String name;
        if (index == 0) {
          name = t.themes.kDefault;
        } else {
          final obj = json.decode(items[index].name);
          final language = ref.read(dioProvider).options.headers['lang'];
          name = obj[language] ?? items[index].name;
        }
        return _ThemeTile(
          name: name,
          assetName: items[index].icon ?? 'assets/theme_classic.png',
          selected: selectedIndex == index,
          onTap: () {
            ref.read(selectedIndexProvider.notifier).set(index);
          },
        );
      },
      separatorBuilder: (_, _) => const SizedBox(height: 10),
    );
  }
}

class _SubmitButton extends ConsumerWidget {
  const _SubmitButton({
    required this.themes,
    required this.selectedIndexProvider
  });
  final List<AppThemeItem> themes;
  final ObjectValueProvider<int> selectedIndexProvider;

  Future<void> onSubmitted(WidgetRef ref) async {
    final selectedIndex = ref.read(selectedIndexProvider)!;
    try {
      showLoading();
      final theme = switch (selectedIndex) {
        0 => null,
        _ => themes[selectedIndex],
      };
      final themeValue = switch (selectedIndex) {
        0 => null,
        _ => json.encode(themes[selectedIndex].toJson())
      };
      final todo = ref.read(appThemeProvider.notifier);
      await todo.switchTo(
        theme,
        willChange: (_, after) {
          ref.read(sharedPrefsProvider).saveTheme(themeValue);
          AppColors.primary = after.colorScheme.primary;
        },
        changed: (_) {
          ref.read(sharedPrefsProvider).saveSelectedTheme(true);
        }
      );
      hideLoading();
      showToast(t.themes.changed);
    } catch (e) {
      showErrorToast(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedIndexProvider);
    final theme = themes[selectedIndex!];
    final canSwitch = ref.read(appThemeProvider.notifier).canSwitchTo(theme);
    ButtonState state = canSwitch ? .enabled : .disabled;
    debugPrint('$canSwitch $state');
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: Platform.isAndroid ? 24 : 0),
        child: StateButton(
          label: t.themes.confirm,
          state: state,
          onPressed: () async {
            onSubmitted(ref);
          },
        ),
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.name,
    required this.assetName,
    required this.selected,
    required this.onTap
  });
  final String name;
  final String assetName;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = switch (selected) {
      true => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: AppColors.primary,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      _ => RoundedRectangleBorder(
        side: BorderSide.none,
        borderRadius: BorderRadius.circular(16),
      ),
    };

    final imageView = switch (assetName.startsWith('http')) {
      true => Image.network(assetName, fit: .cover, width: double.infinity,),
      _ => Image.asset(assetName, fit: .cover, width: double.infinity,),
    };

    Widget child = Container(
      clipBehavior: .hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16)
      ),
      child: Stack(
        children: [
          const SizedBox.expand(),
          imageView,
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 36,
            child: Container(
              color: Colors.white54,
              child: Center(child: Text(name)),
            ),
          ),
        ],
      ),
    );

    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: selected ? 5 : 0,
        shadowColor: Colors.grey.shade50,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        shape: shape,
        borderOnForeground: true,
        child: AspectRatio(aspectRatio: 2, child: child,),
      ),
    );
  }
}
