import 'package:flutter/material.dart';

import 'colors.dart';
import 'globals.dart';

/// Return true on confirmed, false or null on cancelled
Future<bool?> showClosableDialog({
  BuildContext? context,
  String? titleText,
  String? contentText,
  Widget? content,
  required String confirmButtonText,
  VoidCallback? onConfirm,
}) async {
  return showDialog<bool>(
    context: context ?? rootNavigatorKey.currentContext!,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        alignment: const Alignment(0, -0.3),
        titlePadding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        title: _DialogTitleWidget(titleText ?? ''),
        content:
            content ??
            switch (contentText) {
              final contentText? => Text(
                contentText,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(color: AppColors.grey777),
                textAlign: TextAlign.center,
              ),
              null => null,
            },
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton(
                onPressed: () {
                  if (onConfirm != null) {
                    onConfirm.call();
                  } else {
                    Navigator.of(context).pop(true);
                  }
                },
                child: Text(confirmButtonText),
              ),
            ],
          ),
        ],
      );
    },
  );
}

class _DialogTitleWidget extends StatelessWidget {
  final String title;
  const _DialogTitleWidget(this.title);

  @override
  Widget build(BuildContext context) {
    const iconSize = 16.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        const IconButton(onPressed: null, icon: SizedBox(width: iconSize)),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: const Icon(Icons.close, size: iconSize),
        ),
      ],
    );
  }
}
