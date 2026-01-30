import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../widgets/sheets.dart';
import '../utils/colors.dart';

/// sample alert
/// 
/// ```
/// +---------------------------------+
/// | [title]                 [close] |
/// |                                 |
/// |         [custom widget]         |
/// |                                 |
/// |         [   message   ]         |
/// |                                 |
/// |        [ button's title ]       |
/// +---------------------------------+
/// ```
/// 
class Alert {
  /// show sample alert with given info.
  /// 
  /// [context] required.
  /// 
  /// [title] option for `title`
  /// 
  /// [slot] option for `custom widget`
  /// 
  /// [message] option for `message`
  /// 
  /// [onClose] option for `close`
  /// 
  /// [onSubmitted] option for `button`
  static Future<T?> show<T>({
    required BuildContext context,
    String? title,
    TextStyle? titleStyle,
    Widget? slot,
    String? message,
    TextStyle? messageStyle,
    String? submitText,
    TextStyle? submitTextStyle,
    String? cancelText,
    TextStyle? cancelTextStyle,
    VoidCallback? onClose,
    VoidCallback? onSubmitted,
    bool isCancelable = true,
    Color barrierColor = const Color(0x80000000)
  }) {
    return showGeneralDialog(
      context: context, 
      barrierLabel: 'Dismiss',
      barrierColor: barrierColor,
      barrierDismissible: isCancelable,
      pageBuilder: (context, _, _) {
        return _AlertView(
          title: title,
          titleStyle: titleStyle,
          slot: slot,
          message: message,
          messageStyle: messageStyle,
          submitText: submitText,
          submitTextStyle: submitTextStyle,
          cancelText: submitText,
          cancelTextStyle: submitTextStyle,
          onClose: onClose,
          onSubmitted: onSubmitted,
        );
      }
    );
  }

  static Future<bool> confirm(
    BuildContext context,
    {
      /// showDialog params
      bool barrierDismissible = false,
      bool useSafeArea = true,
      bool useRootNavigator = true,
      RouteSettings? routeSettings,
      /// Dialog params
      Color backgroundColor = Colors.white,
      double? elevation,
      Color? shadowColor,
      Color? surfaceTintColor,
      Duration insetAnimationDuration = const Duration(milliseconds: 100),
      Curve insetAnimationCurve = Curves.decelerate,
      EdgeInsets insetPadding = const .symmetric(horizontal: 15, vertical: 16),
      Clip? clipBehavior,
      ShapeBorder shape = const RoundedRectangleBorder(
        borderRadius: .all(.circular(16)),
      ),
      AlignmentGeometry? alignment,
      BoxConstraints? constraints,
      /// widget params
      String? title,
      Widget? content,
      Widget? confrim,
      Widget? cancel,
    }
  ) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      useSafeArea: useSafeArea,
      useRootNavigator: useRootNavigator,
      routeSettings: routeSettings,
      builder:(context) => Dialog(
        backgroundColor: backgroundColor,
        elevation: elevation,
        shadowColor: shadowColor,
        surfaceTintColor: surfaceTintColor,
        insetAnimationDuration: insetAnimationDuration,
        insetAnimationCurve: insetAnimationCurve,
        insetPadding: insetPadding,
        clipBehavior: clipBehavior,
        shape: shape,
        alignment: alignment,
        constraints: constraints,
        child: Container(
          padding: insetPadding,
          decoration: BoxDecoration(
            borderRadius: .circular(16),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFEAF4FF), // 左上淡蓝
                Color(0xFFFFF4EC), // 右上淡暖
                Color(0xFFFFFFFF), // 底部白
              ],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
          child: Column(
            spacing: 10,
            mainAxisSize: .min,
            mainAxisAlignment: .spaceBetween,
            children: [
              if (title != null) SheetTitle(title: Text(title, textAlign: .center, style: const .new(color: AppColors.text, fontSize: 18, fontWeight: .w500))),
              if (content != null) Flexible(child: content),
              Row(
                spacing: 10,
                mainAxisAlignment: .spaceBetween,
                children: [
                  Expanded(
                    child: cancel ?? TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.greyEE, width: 1),
                        shape: RoundedRectangleBorder(borderRadius: .circular(12)),
                      ),
                      onPressed: () => Navigator.of(context).pop(false), 
                      child: const Text('取消', style: .new(color: AppColors.text, fontSize: 16)),
                    ),
                  ),
                  Expanded(
                    child: confrim ?? TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: .circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(true), 
                      child: const Text('确认', style: .new(color: Colors.white, fontSize: 16)),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    ).then((isOk) => isOk ?? false);
  }
}

class _AlertView extends StatelessWidget {
  const _AlertView({
    this.title,
    this.titleStyle,
    this.slot,
    this.message,
    this.messageStyle,
    this.cancelText,
    this.cancelTextStyle,
    this.submitText,
    this.submitTextStyle,
    this.onClose,
    this.onSubmitted
  });

  final String? title;
  final TextStyle? titleStyle;
  final Widget? slot;
  final String? message;
  final TextStyle? messageStyle;
  final String? cancelText;
  final TextStyle? cancelTextStyle;
  final String? submitText;
  final TextStyle? submitTextStyle;
  final VoidCallback? onClose;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {

    /// title 
    late final titleView = Text(
      title!, 
      style: titleStyle ?? const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold
      ),
      overflow: TextOverflow.ellipsis,
    );

    /// close button
    final closeButton = CloseButton(
      onPressed: () {
        Navigator.of(context).pop();
        onClose?.call();
      },
    );

    /// title + close button
    Widget headerView = Row(
      children: [
        if (title != null)
          Expanded(child: titleView),
        closeButton
      ],
    );
    headerView = Padding(
      padding: const EdgeInsets.only(left: 20, right: 5, top: 10, bottom: 10),
      child: headerView,
    );

    /// message
    late final messageView = Text(
      message!, 
      style: messageStyle ?? const TextStyle(
        fontSize: 14,
      ),
      textAlign: TextAlign.center,
    );

    /// action button
    late final submitButton = CupertinoButton(
      onPressed: () {
        Navigator.of(context).pop();
        onSubmitted?.call();
      },
      child: Text(
        submitText!, 
        style: submitTextStyle ?? const TextStyle(
          fontSize: 18,
          color: AppColors.primary,
          fontWeight: FontWeight.bold
        ),
        textAlign: TextAlign.center,
      ), 
    );

    /// wrap views
    Widget contentView = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        headerView,
        if (slot != null)
          slot!,
        if (message != null)
          FractionallySizedBox(
            widthFactor: 0.7,
            child: Padding(padding: const EdgeInsets.symmetric(vertical: 15), child: messageView),
          ),
        if (submitText != null)
          submitButton
      ],
    );

    /// wrap into a container
    contentView = Container(
      padding: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15)
      ),
      child: contentView
    );

    /// width fractor
    contentView = FractionallySizedBox(
      widthFactor: 0.75,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          contentView
        ],
      ),
    );

    return Material(
      type: MaterialType.transparency,
      child: contentView,
    );
  }
}