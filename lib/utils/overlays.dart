import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:toastification/toastification.dart';

import 'globals.dart';

enum ToastType {
  none(toastificationType: ToastificationType.success),
  success(toastificationType: ToastificationType.success),
  info(toastificationType: ToastificationType.info),
  warning(toastificationType: ToastificationType.warning),
  error(toastificationType: ToastificationType.error);

  final ToastificationType toastificationType;

  const ToastType({required this.toastificationType});
}

void showToast(
  String description, {
  String? title,
  ToastType type = ToastType.none,
  Duration? duration = const Duration(seconds: 3),
}) async {
  toastification.show(
    description: Text(description),
    title: switch (title) {
      final title? => Text(title),
      null => null,
    },
    style: ToastificationStyle.fillColored,
    autoCloseDuration: duration,
    type: type.toastificationType,
    showIcon: type != ToastType.none,
    showProgressBar: false,
  );
}

void dismissToast({bool delayForAnimation = false}) {
  toastification.dismissAll(delayForAnimation: delayForAnimation);
}

void showLoading() {
  rootNavigatorKey.currentContext!.loaderOverlay.show();
}

void hideLoading() {
  rootNavigatorKey.currentContext!.loaderOverlay.hide();
}
