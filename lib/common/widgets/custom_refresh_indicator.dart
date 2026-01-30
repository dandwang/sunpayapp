import 'dart:async';
import 'dart:math';

import 'package:flutter/cupertino.dart' hide RefreshCallback;
import 'package:flutter/material.dart' hide RefreshIndicatorStatus;

import '../../extensions/generics.dart';
import '../../i18n/strings.g.dart';

enum RefreshIndicatorStatus {
  drag, // 拖拽
  cancel, // 取消

  refresh, // 准备刷新
  refreshing, // 刷新中
  refreshed, // 刷新完成

  displacement, // 二楼
}

class CustomRefreshIndicator extends StatefulWidget {
  const CustomRefreshIndicator({
    super.key,
    this.strict = false,
    this.duration = Durations.extralong4,
    this.header,
    required this.children,
    this.displacement,
    this.headerHeight,
    this.edgeOffset = 0,
    required this.onRefresh,
    this.color,
    this.backgroundColor = Colors.grey,
    this.hasIndicator = false,
    this.onHorizontalDragUpdate,
  });

  // 严格模式（下拉距离不允许超出 displacement）
  final bool strict;
  // 刷新组件停留的最短周期
  final Duration duration;
  // 二楼
  final Widget? header;
  // listview 的 children
  final List<Widget> children;
  // 距离顶部的偏移量（主要用于绕过不规则屏幕的遮挡的部分）
  final double edgeOffset;
  // 下拉阶段变化高度系数
  final double? displacement;
  // 最终停留高度(二楼呈现的实际)
  final double? headerHeight;
  // 刷新请求的方法
  final RefreshCallback? onRefresh;
  // 刷新组件文本颜色
  final Color? color;
  // 刷新组件背景颜色
  final Color backgroundColor;
  // 是否有标识
  final bool hasIndicator;
  // 横向拖拽回调
  final void Function(double dx)? onHorizontalDragUpdate;

  @override
  CustomRefreshIndicatorState createState() => CustomRefreshIndicatorState();
}

class CustomRefreshIndicatorState extends State<CustomRefreshIndicator> with TickerProviderStateMixin<CustomRefreshIndicator> {
  late final displacement = widget.displacement ?? MediaQuery.of(context).size.height;
  final scrollController = ScrollController();

  double _offsetY = 0;
  RefreshIndicatorStatus? status;

  double get headerHeight => widget.headerHeight ?? displacement;

  Color get color {
    if (widget.color.isNotNull) {
      return widget.color!;
    }

    final hsl = HSLColor.fromColor(widget.backgroundColor);
    return hsl.withHue((hsl.hue + 180) % 360).withAlpha(offsetY / displacement).toColor();
  }

  double get offsetY => _offsetY;
  set offsetY (double value) {
    if (![RefreshIndicatorStatus.displacement, RefreshIndicatorStatus.refreshing].contains(status)) {
      status = switch (value + 5/* FIX: 三星设备触摸滑动事件是不连续的 */) {
        double val when val < displacement / 2 => RefreshIndicatorStatus.cancel,
        double val when val < displacement || widget.header.isNull => RefreshIndicatorStatus.refresh,
        double val when val >= displacement => RefreshIndicatorStatus.displacement,
        _ => RefreshIndicatorStatus.drag,
      };
    }

    setState(() {
      _offsetY = max(0, value); // 偏移量不允许为负数（视图不允许移动到超出顶部的距离）
    });
  }

  Widget? get indicator => switch(status) {
    RefreshIndicatorStatus.cancel => Row(
      spacing: 5,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.arrow_circle_down_sharp, color: color),
        Text(t.refresh.cancel, style: TextStyle(color: color)),
      ],
    ),
    RefreshIndicatorStatus.refresh => Row(
      spacing: 5,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.arrow_circle_up_sharp, color: color),
        Text(t.refresh.refresh, style: TextStyle(color: color)),
      ],
    ),
    RefreshIndicatorStatus.refreshing => FutureBuilder(
      future: handleRefresh(),
      builder: (context, asyncSnapshot) {
        return Row(
          spacing: 5,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CupertinoActivityIndicator(radius: 12, color: color),
            Text('${t.refresh.refreshing}...', style: TextStyle(color: color)),
          ],
        );
      }
    ),
    RefreshIndicatorStatus.refreshed => FutureBuilder(
      future: Future.delayed(widget.duration).whenComplete(() => offsetY = 0),
      builder: (context, asyncSnapshot) {
        return Row(
          spacing: 5,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline_sharp, color: color),
            Text(t.refresh.refreshed, style: TextStyle(color: color)),
          ],
        );
      }
    ),
    RefreshIndicatorStatus.displacement => widget.header,
    _ => const SizedBox.shrink(),
  };

  Future<void> handleRefresh() {
    return Future.wait([
      Future.delayed(widget.duration),
      if (widget.onRefresh.isNotNull) widget.onRefresh!(),
    ]).whenComplete(() => setState(() {
      status = RefreshIndicatorStatus.refreshed;
    }));
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: AnimatedContainer(
            duration: Durations.short3,
            width: double.infinity,
            color: widget.backgroundColor,
            alignment: Alignment.topLeft,
            padding: EdgeInsets.only(
              bottom: 5,
              left: 10,
              right: 10,
              top: max((widget.strict ? min(headerHeight, offsetY) : offsetY) - widget.edgeOffset, 0),
            ),
            // child: widget.header,
            child: indicator,
          )
        ),
        // widget.child,
        AnimatedPositioned(
          curve: Curves.linearToEaseOut,
          duration: Durations.short3,
          top: widget.strict ? min(offsetY, headerHeight) : offsetY,
          left: 0,
          right: 0,
          bottom: 0,
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerMove:(event) {
              if (status == RefreshIndicatorStatus.refreshing) { // 刷新中
                return;
              }

              final ScrollController(:offset, position:ScrollPosition(:minScrollExtent)) = scrollController;
              if (offset > minScrollExtent) return; // 滚动条未到达顶部

              final Offset(:dx, :dy) = event.delta;
              if (dy.abs() <= dx.abs()) { // 横向滑动
                if (status == RefreshIndicatorStatus.displacement) {
                  widget.onHorizontalDragUpdate?.call(dx);
                }

                return;
              }

              // offsetY += dy;
              offsetY += offsetY < displacement || dy.isNegative ? dy : dy * (1 / sqrt(offsetY - displacement + 1)); // 超过 displacement 后，增加阻力
            },
            onPointerUp: (event) {
              if (status == RefreshIndicatorStatus.cancel) { // 取消下拉
                offsetY = 0;
                return;
              }

              scrollController.jumpTo(0); // 滚动条归位
              if (status == RefreshIndicatorStatus.refresh) { // 准备刷新
                status = RefreshIndicatorStatus.refreshing; // 触发刷新
                offsetY = headerHeight;
                return;
              }

              if (status == RefreshIndicatorStatus.displacement) { // 回弹到设定的二楼高度
                if (offsetY >= headerHeight - 5/* 允许微小的抖动值 */) {
                  offsetY = headerHeight;
                  return;
                }

                offsetY = 0;
                status = RefreshIndicatorStatus.drag;
                return;
              }
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/background_grey.png'),
                  fit: BoxFit.fill,
                ),
              ),
              child: ListView(
                shrinkWrap: false,
                controller: scrollController,
                // physics: AlwaysScrollableScrollPhysics(),
                physics: offsetY > 0 ? const NeverScrollableScrollPhysics() : const ClampingScrollPhysics(),
                children: [
                  Column( // 下拉标识
                    spacing: 3.5,
                    children: [
                      ...List.generate(
                        2,
                        (index) => Container(
                          width: 23 - (index * 5),
                          height: 1.5,
                          color: widget.hasIndicator ? Colors.grey : Colors.transparent,
                        ),
                      ),
                      const SizedBox.shrink(),
                    ],
                  ),
                  ...widget.children,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}