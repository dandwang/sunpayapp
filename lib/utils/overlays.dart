import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:toastification/toastification.dart';

import '../extensions/object.dart';
import 'globals.dart';

void showToast(
  String msg, {
  BuildContext? context,
  Duration duration = const Duration(seconds: 2),
}) async {
  toastification.showCustom(
    context: context ?? rootNavigatorKey.currentContext,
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
            msg,
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ),
      );
    },
  );
}

void showErrorToast(
  Object e, {
  BuildContext? context,
  Duration duration = const Duration(seconds: 2),
}) => showToast(e.errorMessage, context: context, duration: duration);

void showLoading() {
  // rootNavigatorKey.currentContext!.loaderOverlay.show();
  EasyLoading.show();
}

void hideLoading() => hideOverlay();

void showOverlay(Widget widget) {
  // rootNavigatorKey.currentContext!.loaderOverlay.show(
  //   widgetBuilder: (_) => widget,
  // );
  showLoading();
}

void hideOverlay() {
  // rootNavigatorKey.currentContext!.loaderOverlay.hide();
  EasyLoading.dismiss();
}
