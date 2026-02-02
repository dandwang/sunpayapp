import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

import '../extensions/object.dart';
import '../widgets/overlays.dart';
import 'globals.dart';

OverlayEntry? _overlayEntry;

void showLoading({
  BuildContext? context,
  Color? backgroundColor = Colors.transparent,
}) {
  showOverlay(
    const LoadingOverlay(),
    context: context,
    backgroundColor: backgroundColor,
  );
}

void hideLoading() {
  hideOverlay();
}

void showOverlay(
  Widget overlay, {
  BuildContext? context,
  Color? backgroundColor = Colors.transparent,
}) {
  _removeOverlay();
  _addOverlay(
    context: context,
    builder: (_) => Container(color: backgroundColor, child: overlay),
  );
}

void hideOverlay() {
  _removeOverlay();
}

void showToast(
  String msg, {
  BuildContext? context, // necessary for non-root navigator
  Duration duration = const Duration(seconds: 2),
}) async {
  toastification.showCustom(
    context: context,
    alignment: const Alignment(0, 0),
    autoCloseDuration: duration,
    builder: (context, item) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(16),
          constraints: const BoxConstraints(minWidth: 120, maxWidth: 240),
          decoration: BoxDecoration(
            color: Colors.black87,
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
  /// Ingore 'Bad State: xxx'
  if (e is StateError) return;
  final msg = e.errorMessage;
  // do nothing if there is no msg.
  // for example: api returns error code 401
  if (msg == null || msg.isEmpty) return;
  showToast(msg, context: context, duration: duration);
}

void _addOverlay({BuildContext? context, required WidgetBuilder builder}) {
  if (rootNavigatorKey.currentContext == null) return;
  _removeOverlay();
  _overlayEntry = OverlayEntry(builder: builder);
  Overlay.of(
    context ?? rootNavigatorKey.currentContext!,
    rootOverlay: true,
  ).insert(_overlayEntry!);
}

void _removeOverlay() {
  _overlayEntry
    ?..remove()
    ..dispose();
  _overlayEntry = null;
}
