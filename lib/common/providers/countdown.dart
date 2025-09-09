import 'package:quiver/async.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'countdown.g.dart';

@riverpod
class Countdown extends _$Countdown {
  CountdownTimer? _countdownTimer;

  @override
  Duration? build([String id = '']) {
    ref.onDispose(() {
      stop();
    });
    return null;
  }

  void start(
    Duration duration, [
    Duration increment = const Duration(seconds: 1),
  ]) {
    // show countdown with start value
    state = duration;
    // create countdown timer and listen to its changes
    _countdownTimer?.cancel();
    _countdownTimer = CountdownTimer(duration, increment)
      ..listen(
        (timer) {
          state = timer.remaining;
        },
        onDone: () {
          state = null;
        },
      );
  }

  void stop() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    state = null;
  }
}
