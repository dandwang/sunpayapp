extension DurationExtension on Duration {
  int get inRoundedSeconds {
    return (inMilliseconds / 1000).round();
  }
}
