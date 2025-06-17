import 'package:flutter/material.dart';

Future<T?> showAppSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext) builder,
  Color backgroundColor = Colors.white,
  bool isScrollControlled = true,
  bool useRootNavigator = true,
  bool useSafeArea = false,
  double maxHeightRatio = 0.9
}) async {
  return await showModalBottomSheet(
    context: context,
    builder: builder,
    isScrollControlled: isScrollControlled,
    useRootNavigator: useRootNavigator,
    useSafeArea: useSafeArea,
    backgroundColor: backgroundColor,
    scrollControlDisabledMaxHeightRatio: maxHeightRatio,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
  );
}
