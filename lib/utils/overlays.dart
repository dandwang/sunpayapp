import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loader_overlay/loader_overlay.dart';
// import 'package:toastification/toastification.dart';

import '../extensions/object.dart';
import 'globals.dart';

FToast? _fToast;
// enum ToastType {
//   none(toastificationType: ToastificationType.success),
//   success(toastificationType: ToastificationType.success),
//   info(toastificationType: ToastificationType.info),
//   warning(toastificationType: ToastificationType.warning),
//   error(toastificationType: ToastificationType.error);

//   final ToastificationType toastificationType;

//   const ToastType({required this.toastificationType});
// }

void showToast(
  String msg, {
  Duration duration = const Duration(seconds: 2),
}) async {
  // toastification.showCustom(
  //   alignment: const Alignment(0, 0),
  //   autoCloseDuration: duration,
  //   builder: (context, item) {
  //     return Center(
  //       child: Container(
  //         padding: const EdgeInsets.all(16),
  //         constraints: const BoxConstraints(minWidth: 120, maxWidth: 240),
  //         decoration: BoxDecoration(
  //           color: Colors.black.withAlpha(205),
  //           borderRadius: BorderRadius.circular(12),
  //         ),
  //         child: Text(
  //           description,
  //           style: const TextStyle(color: Colors.white),
  //           textAlign: TextAlign.center,
  //         ),
  //       ),
  //     );
  //   },
  // );
  if (_fToast == null) {
    _fToast = FToast();
    _fToast!.init(rootNavigatorKey.currentContext!);
  }
  _fToast!.showToast(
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
    gravity: ToastGravity.CENTER,
    toastDuration: duration,
  );
}

void showErrorToast(Object e) => showToast(e.errorMessage);

void showLoading() {
  rootNavigatorKey.currentContext!.loaderOverlay.show();
}

void hideLoading() => hideOverlay();

void showOverlay(Widget widget) {
  rootNavigatorKey.currentContext!.loaderOverlay.show(
    widgetBuilder: (_) => widget,
  );
}

void hideOverlay() {
  rootNavigatorKey.currentContext!.loaderOverlay.hide();
}
