import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:sunpay/widgets/overlays.dart';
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
  // toastification.show(
  //   description: Text(description),
  //   title: switch (title) {
  //     final title? => Text(title),
  //     null => null,
  //   },
  //   style: ToastificationStyle.fillColored,
  //   autoCloseDuration: duration,
  //   type: type.toastificationType,
  //   showIcon: type != ToastType.none,
  //   showProgressBar: false,
  // );
  toastification.showCustom(
    alignment: const Alignment(0, 0),
    autoCloseDuration: duration,
    builder: (context, item) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(16),
          constraints: const BoxConstraints(minWidth: 120, maxWidth: 240),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(205),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            description,
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ),
      );
    },
  );
}

void showErrorToast(Object e) {
  final errorMessage = e is DioException ? '${e.message}' : '$e';
  showToast(errorMessage, type: ToastType.error);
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

void showOverlay(Widget widget) {
  rootNavigatorKey.currentContext!.loaderOverlay.show(
    widgetBuilder: (_) => widget,
  );
}

void hideOverlay() {
  rootNavigatorKey.currentContext!.loaderOverlay.hide();
}
