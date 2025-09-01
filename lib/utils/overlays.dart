import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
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
}) {
  final msg = e.errorMessage;
  // do nothing if there is no msg. 
  // for example: api returns error code 401
  if (msg == null) return;  
  /// Ingore 'Bad State: xxx'
  if (msg.toLowerCase().startsWith('bad state')) {
    return;
  }
  showToast(msg, context: context, duration: duration);
}

void showLoading({ bool userInteraction = true, }) {
  // rootNavigatorKey.currentContext!.loaderOverlay.show();
  EasyLoading.show(
    maskType: userInteraction ? null : EasyLoadingMaskType.clear,
  );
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
