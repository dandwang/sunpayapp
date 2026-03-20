import 'package:flutter/material.dart';

Future<T?> showAppSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext) builder,
  Color backgroundColor = Colors.white,
  bool isScrollControlled = true,
  bool useRootNavigator = true,
  bool useSafeArea = false,
  bool hasPadding = false,
  bool isDismissible = true,
  Clip? clipBehavior,
  double maxHeightRatio = 0.9
}) async {
  final paddingWidget = hasPadding ? Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: builder(context),
  ) : builder(context);

  return await showModalBottomSheet(
    context: context,
    isDismissible: isDismissible,
    builder: useSafeArea ? (context) => SafeArea(
      child: paddingWidget
    ) : (context) => paddingWidget,
    isScrollControlled: isScrollControlled,
    useRootNavigator: useRootNavigator,
    useSafeArea: useSafeArea,
    backgroundColor: backgroundColor,
    scrollControlDisabledMaxHeightRatio: maxHeightRatio,
    clipBehavior: clipBehavior,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: .circular(16)),
    ),
  );
}
