import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class CustomTabController extends StatelessWidget {
  final int length;
  final int initialIndex;
  final Duration? animationDuration;
  final Widget Function(BuildContext context, TabController controller) builder;

  const CustomTabController({
    super.key,
    required this.length,
    this.initialIndex = 0,
    this.animationDuration,
    required this.builder,
  });

  static ClipRRect tabBar({
    BorderRadiusGeometry borderRadius = .zero,
    CustomClipper<RRect>? clipper,
    Clip clipBehavior = .antiAlias,
    required List<Widget> tabs,
    TabController? controller,
    bool isScrollable = false,
    EdgeInsetsGeometry padding = .zero,
    Color? indicatorColor,
    bool automaticIndicatorColorAdjustment = true,
    double indicatorWeight = 0,
    EdgeInsetsGeometry indicatorPadding = .zero,
    Decoration indicator = const BoxDecoration(), // 去掉指示器
    TabBarIndicatorSize indicatorSize = .label,
    Color? dividerColor,
    double dividerHeight = 0, // 去掉下划线
    Color labelColor = Colors.transparent,
    TextStyle? labelStyle,
    EdgeInsetsGeometry labelPadding = .zero, // 去掉默认间距
    Color? unselectedLabelColor,
    TextStyle? unselectedLabelStyle,
    DragStartBehavior dragStartBehavior = .start,
    WidgetStateProperty<Color?>? overlayColor,
    MouseCursor? mouseCursor,
    bool? enableFeedback,
    void Function(int index)? onTap,
    void Function(bool, int index)? onHover,
    void Function(bool, int index)? onFocusChange,
    ScrollPhysics? physics,
    InteractiveInkFeatureFactory? splashFactory,
    BorderRadius? splashBorderRadius,
    TabAlignment? tabAlignment,
    TextScaler? textScaler,
    TabIndicatorAnimation? indicatorAnimation,
  }) => ClipRRect(
    borderRadius: borderRadius,
    clipper: clipper,
    clipBehavior: clipBehavior,
    child: ColoredBox(
      color: labelColor,
      child: TabBar(
        tabs: tabs,
        controller: controller,
        isScrollable: isScrollable,
        padding: padding,
        indicatorColor: indicatorColor,
        automaticIndicatorColorAdjustment: automaticIndicatorColorAdjustment,
        indicatorWeight: indicatorWeight,
        indicatorPadding: indicatorPadding,
        indicator: indicator,
        indicatorSize: indicatorSize,
        dividerColor: dividerColor,
        dividerHeight: dividerHeight,
        labelColor: labelColor,
        labelStyle: labelStyle,
        labelPadding: labelPadding,
        unselectedLabelColor: unselectedLabelColor,
        unselectedLabelStyle: unselectedLabelStyle,
        dragStartBehavior: dragStartBehavior,
        overlayColor: overlayColor,
        mouseCursor: mouseCursor,
        enableFeedback: enableFeedback,
        onTap: onTap,
        onHover: onHover,
        onFocusChange: onFocusChange,
        physics: physics,
        splashFactory: splashFactory,
        splashBorderRadius: splashBorderRadius,
        tabAlignment: tabAlignment,
        textScaler: textScaler,
        indicatorAnimation: indicatorAnimation,
      ),
    ),
  );

  static DefaultTabController expand({
    required int length,
    int initialIndex = 0,
    final Duration? animationDuration,
    required /* TabBar */Widget Function(BuildContext context, TabController controller) tabBarBuilder,
    required TabBarView Function(BuildContext context, TabController controller) tabBarViewBuild,
  }) => .new(
    length: length,
    initialIndex: initialIndex,
    animationDuration: animationDuration,
    child: Builder(
      builder: (context) {
        late final controller = DefaultTabController.of(context);

        return AnimatedBuilder(
          animation: controller,
          builder: (context, _) => Column(
            children: [
              tabBarBuilder(context, controller),
              Expanded(child: tabBarViewBuild(context, controller)),
            ],
          ),
        );
      }
    ),
  );

  @override
  Widget build(BuildContext context) {

    return DefaultTabController(
      length: length,
      initialIndex: initialIndex,
      animationDuration: animationDuration,
      child: Builder(
        builder: (context) {
          late final controller = DefaultTabController.of(context);

          return AnimatedBuilder(
            animation: controller,
            builder: (context, _) => builder(context, controller),
          );
        }
      ),
    );
  }
}