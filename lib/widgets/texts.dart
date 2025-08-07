import 'package:flutter/material.dart';

class MultilinedText extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const MultilinedText({required this.text, this.style, super.key});

  @override
  Widget build(BuildContext context) {
    final lines = text.trim().split('\n');
    return lines.length > 1
        ? ListView(
          shrinkWrap: true,
          children: [for (final line in lines) _OneLinedText(line, style)],
        )
        : Text(text, style: style, textAlign: TextAlign.center);
  }
}

class _OneLinedText extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const _OneLinedText(this.text, this.style);

  @override
  Widget build(BuildContext context) {
    // indent by "1", "2"... or "•"
    final regExp = RegExp(r'^(\d+\.*|•)\s*(.*)\s*$');
    final match = regExp.firstMatch(text);
    if (match != null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(match[1]!, style: style),
          const SizedBox(width: 4),
          Expanded(child: Text(match[2]!, style: style)),
        ],
      );
    } else {
      return Text(text, style: style);
    }
  }
}
