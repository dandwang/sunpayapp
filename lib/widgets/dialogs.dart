import 'package:flutter/material.dart';

class DialogTitle extends StatelessWidget {
  final String title;
  const DialogTitle({super.key, required this.title});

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
