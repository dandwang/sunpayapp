import 'package:flutter/material.dart';
import 'package:sunpay/utils/colors.dart';

Future<T?> showAppSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext) builder,
  Color? backgroundColor = Colors.white,
  bool isScrollControlled = true,
  bool useRootNavigator = true,
  bool useSafeArea = false,
}) async {
  return await showModalBottomSheet(
    context: context,
    builder: builder,
    isScrollControlled: isScrollControlled,
    useRootNavigator: useRootNavigator,
    useSafeArea: useSafeArea,
    backgroundColor: backgroundColor ?? AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
  );
}
