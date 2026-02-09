import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 在指定时间窗口内连续点击达到次数时触发 [onTrigger]；超时则计数清零。
class MultiTapTrigger extends StatefulWidget {
  const MultiTapTrigger({
    super.key,
    required this.child,
    required this.onTrigger,
    this.time = const Duration(milliseconds: 500),
    this.totalTap = 8,
    this.hitSlop,
  });

  final Widget child;
  final VoidCallback onTrigger;
  final Duration time;
  final int totalTap;
  final EdgeInsetsGeometry? hitSlop;

  @override
  State<MultiTapTrigger> createState() => _MultiTapTriggerState();
}

class _MultiTapTriggerState extends State<MultiTapTrigger> {
  int _count = 0;
  Timer? _timer;

  void _onTap() {
    _timer?.cancel();
    _count++;
    if (_count >= widget.totalTap) {
      _count = 0;
      widget.onTrigger();
      return;
    }
    _timer = Timer(widget.time, () {
      if (mounted) setState(() => _count = 0);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget child = widget.child;
    if (widget.hitSlop != null) {
      child = Padding(padding: widget.hitSlop!, child: child);
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _onTap,
      child: child,
    );
  }
}

class Avatar extends ConsumerWidget {
  final String? avatar;
  final BoxFit fit;
  final double? width;
  final double? height;
  const Avatar({
    super.key,
    this.avatar,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return avatar?.isNotEmpty ?? false
        ? CachedNetworkImage(
          imageUrl: avatar!,
          width: width,
          height: height,
          fit: fit,
        )
        : Image.asset(
          'assets/avatar_placeholder.png',
          width: width,
          height: height,
          fit: fit,
        );
  }
}

class OvalAvatar extends StatelessWidget {
  final String? avatar;
  final BoxFit fit;
  final double? width;
  final double? height;
  const OvalAvatar({
    super.key,
    this.avatar,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) => ClipOval(
    child: Avatar(avatar: avatar, width: width, height: height, fit: fit),
  );
}
