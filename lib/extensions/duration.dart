extension DurationExtension on Duration {
  String formatted({bool firstNonZeroFieldPadding = false}) {
    if (inHours == 0) {
      if (inMinutes == 0) {
        return ss(firstNonZeroFieldPadding);
      } else {
        return '${mm(firstNonZeroFieldPadding)}:${ss(true)}';
      }
    } else {
      return '${hh(true)}:${mm(true)}:${ss(true)}';
    }
  }

  String hh(bool padding) {
    final s = inHours.toString();
    return padding ? _padLeft(s) : s;
  }

  String mm(bool padding) {
    final s = (inMinutes % 60).toString();
    return padding ? _padLeft(s) : s;
  }

  String ss(bool padding) {
    final s = (inRoundedSeconds % 60).toString();
    return padding ? _padLeft(s) : s;
  }

  int get inRoundedSeconds {
    return (inMilliseconds / 1000).round();
  }
}

String _padLeft(String s) {
  return s.padLeft(2, '0');
}
