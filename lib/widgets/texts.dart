import 'package:flutter/material.dart';

class MultilinedText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  const MultilinedText({
    required this.text,
    this.style,
    this.textAlign,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final segments = text.trim().split('\n');
    return segments.length > 1
        ? ListView(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            children: [
              for (final segment in segments)
                NextLineIndentedText(text: segment.trim(), style: style),
            ],
          )
        : Text(text, style: style, textAlign: textAlign);
  }
}

class NextLineIndentedText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  const NextLineIndentedText({
    required this.text,
    this.style,
    this.textAlign,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // indent next line if the first line starts with "1 abc" or "2. abc" or "• abc" or "- abc"
    final regExp = RegExp(r'^(\d+\.*|•|-)\s*(.*)$');
    final match = regExp.firstMatch(text);
    if (match != null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(match[1]!, style: style),
          const SizedBox(width: 4),
          Expanded(
            child: Text(match[2]!, style: style, textAlign: textAlign),
          ),
        ],
      );
    } else {
      return Text(text, style: style, textAlign: textAlign);
    }
  }
}
