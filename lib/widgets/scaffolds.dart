import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '/modules/theme/providers.dart';

/// [AppScaffold]是通用控件, 自动根据主题设置背景颜色
class AppScaffold extends ConsumerWidget {
  const AppScaffold({
    super.key,
    this.useInverse = false,
    this.useSafeArea = true,
    this.beginBackgroundColor,
    this.endBackgroundColor,
    this.backgroundAssetName,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.floatingActionButtonAnimator,
    this.persistentFooterButtons,
    this.persistentFooterAlignment = AlignmentDirectional.centerEnd,
    this.drawer,
    this.onDrawerChanged,
    this.endDrawer,
    this.onEndDrawerChanged,
    this.bottomNavigationBar,
    this.bottomSheet,
    this.resizeToAvoidBottomInset,
    this.primary = true,
    this.drawerDragStartBehavior = DragStartBehavior.start,
    this.extendBody = false,
    this.extendBodyBehindAppBar = true,
    this.drawerScrimColor,
    this.drawerEdgeDragWidth,
    this.drawerEnableOpenDragGesture = true,
    this.endDrawerEnableOpenDragGesture = true,
    this.restorationId,
    this.dismissKeyboardWhenTapOutside = true,
  });

  /// 标记背景色是否使用反色调(仅针对默认主题)
  final bool useInverse;

  /// 标记是否使用安全区域布局
  final bool useSafeArea;

  /// 渐变色, 一般不要使用, 为某些页面开的后门
  final Color? beginBackgroundColor;
  final Color? endBackgroundColor;
  final String? backgroundAssetName;

  /// Refer to [Scaffold.extendBody]
  final bool extendBody;

  /// Refer to [Scaffold.extendBodyBehindAppBar]
  final bool extendBodyBehindAppBar;

  /// 导航栏, 默认背景为透明, 否则显示不了渐变色
  final ScaffoldAppBar? appBar;

  /// Refer to [Scaffold.body]
  final Widget body;

  /// Refer to [Scaffold.floatingActionButton]
  final Widget? floatingActionButton;

  /// Refer to [Scaffold.floatingActionButtonLocation]
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  /// Refer to [Scaffold.floatingActionButtonAnimator]
  final FloatingActionButtonAnimator? floatingActionButtonAnimator;

  /// Refer to [Scaffold.persistentFooterButtons]
  final List<Widget>? persistentFooterButtons;

  /// Refer to [Scaffold.persistentFooterAlignment]
  final AlignmentDirectional persistentFooterAlignment;

  /// Refer to [Scaffold.drawer]
  final Widget? drawer;

  /// Refer to [Scaffold.onDrawerChanged]
  final DrawerCallback? onDrawerChanged;

  /// Refer to [Scaffold.endDrawer]
  final Widget? endDrawer;

  /// Refer to [Scaffold.onEndDrawerChanged]
  final DrawerCallback? onEndDrawerChanged;

  /// Refer to [Scaffold.drawerScrimColor]
  final Color? drawerScrimColor;

  /// Refer to [Scaffold.bottomNavigationBar]
  final Widget? bottomNavigationBar;

  /// Refer to [Scaffold.bottomSheet]
  final Widget? bottomSheet;

  /// Refer to [Scaffold.resizeToAvoidBottomInset]
  final bool? resizeToAvoidBottomInset;

  /// Refer to [Scaffold.primary]
  final bool primary;

  /// Refer to [Scaffold.drawerDragStartBehavior]
  final DragStartBehavior drawerDragStartBehavior;

  /// Refer to [Scaffold.drawerEdgeDragWidth]
  final double? drawerEdgeDragWidth;

  /// Refer to [Scaffold.drawerEnableOpenDragGesture]
  final bool drawerEnableOpenDragGesture;

  /// Refer to [Scaffold.endDrawerEnableOpenDragGesture]
  final bool endDrawerEnableOpenDragGesture;

  /// Refer to [Scaffold.restorationId]
  final String? restorationId;

  /// Dismiss keyboard when tap outside.
  final bool dismissKeyboardWhenTapOutside;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeData = ref.watch(appThemeProvider);
    Color gradientBeginColor;
    Color gradientEndColor;

    final isDefaultTheme = themeData.code == null;
    if (isDefaultTheme) {
      gradientBeginColor = switch (useInverse) {
        true => themeData.colorScheme.inverseSurface,
        _ => themeData.colorScheme.surface,
      };
      gradientEndColor = switch (useInverse) {
        true => themeData.colorScheme.inverseSurface,
        _ => themeData.colorScheme.surface,
      };
    } else {
      gradientBeginColor = themeData.colorSchemeExtensions.scaffoldGradientBeginColor;
      gradientEndColor = themeData.colorSchemeExtensions.scaffoldGradientEndColor;
    }
    if (beginBackgroundColor != null && endBackgroundColor != null) {
      gradientBeginColor = beginBackgroundColor!;
      gradientEndColor = endBackgroundColor!;
    }
    
    Widget child = body;

    /// 如果未被[SafeArea]包裹, 包裹一层
    if (useSafeArea && body is! SafeArea) {
      child = SafeArea(child: child);
    }

    /// add gradient decoration
    child = Container(
      constraints: const BoxConstraints.expand(),
      decoration: BoxDecoration(
        image: backgroundAssetName != null
            ? DecorationImage(
                alignment: Alignment.topCenter,
                image: AssetImage(backgroundAssetName!),
              )
            : null,
        gradient: LinearGradient(
          colors: [gradientBeginColor, gradientEndColor],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, 0.3],
        )
      ),
      child: child,
    );

    /// support dismiss keyboard
    if (dismissKeyboardWhenTapOutside) {
      child = GestureDetector(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: child,
      );
    }

    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      floatingActionButtonAnimator: floatingActionButtonAnimator,
      persistentFooterButtons: persistentFooterButtons,
      persistentFooterAlignment: persistentFooterAlignment,
      drawer: drawer,
      onDrawerChanged: onDrawerChanged,
      endDrawer: endDrawer,
      onEndDrawerChanged: onEndDrawerChanged,
      bottomNavigationBar: bottomNavigationBar,
      bottomSheet: bottomSheet,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      primary: primary,
      drawerDragStartBehavior: drawerDragStartBehavior,
      extendBody: extendBody,
      extendBodyBehindAppBar: extendBodyBehindAppBar,
      drawerScrimColor: drawerScrimColor,
      drawerEdgeDragWidth: drawerEdgeDragWidth,
      drawerEnableOpenDragGesture: drawerEnableOpenDragGesture,
      endDrawerEnableOpenDragGesture: endDrawerEnableOpenDragGesture,
      restorationId: restorationId,
      body: child,
    );
  }
}

class ScaffoldAppBar extends AppBar {
  ScaffoldAppBar({
    super.key,
    super.leading,
    super.automaticallyImplyLeading = true,
    super.title,
    super.actions,
    super.automaticallyImplyActions = true,
    super.flexibleSpace,
    super.bottom,
    super.elevation,
    super.scrolledUnderElevation,
    super.notificationPredicate = defaultScrollNotificationPredicate,
    super.shadowColor,
    super.surfaceTintColor,
    super.shape,
    super.foregroundColor,
    super.iconTheme,
    super.actionsIconTheme,
    super.primary = true,
    super.centerTitle = true,
    super.excludeHeaderSemantics = false,
    super.titleSpacing,
    super.toolbarOpacity = 1.0,
    super.bottomOpacity = 1.0,
    super.toolbarHeight,
    super.leadingWidth,
    super.toolbarTextStyle,
    super.titleTextStyle,
    super.forceMaterialTransparency = false,
    super.useDefaultSemanticsOrder = true,
    super.clipBehavior,
    super.actionsPadding,
    super.animateColor = false,
  }): super(backgroundColor: Colors.transparent, systemOverlayStyle: .dark);
}

class ThunesAppScaffold extends StatelessWidget {
  final Color? backgroundColor;
  final AppBar? appBar;
  final Widget? body;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? bottomNavigationBar;

  const ThunesAppScaffold({
    super.key,
    this.backgroundColor,
    this.appBar,
    this.body,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: appBar,
      extendBodyBehindAppBar: true,
      body: Container(
        constraints: const BoxConstraints.expand(),
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/thunes_background.png'),
            fit: BoxFit.fill,
          ),
        ),
        child: body,
      ),
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}