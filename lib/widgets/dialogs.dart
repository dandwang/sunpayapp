import 'package:flutter/material.dart';

import '../common/utils/text.dart';

class DialogTitle extends StatelessWidget {
  final String title;
  final bool closable;
  const DialogTitle({super.key, required this.title, this.closable = true});

  @override
  Widget build(BuildContext context) {
    const iconSize = 16.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        const IconButton(onPressed: null, icon: SizedBox(width: iconSize)),
        makeText(
          title,
          size: AppFontSize.large,
          weight: AppFontWeight.semiBold,
        ),
        if (closable)
          IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.close, size: iconSize),
          )
        else
          const IconButton(onPressed: null, icon: SizedBox(width: iconSize)),
      ],
    );
  }
}
