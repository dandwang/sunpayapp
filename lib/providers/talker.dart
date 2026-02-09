import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker_flutter/talker_flutter.dart';

part 'talker.g.dart';

@riverpod
Talker talker(Ref ref) {
  return TalkerFlutter.init(
    settings: TalkerSettings(
      useConsoleLogs: false,
      colors: {
        TalkerKey.httpResponse: AnsiPen()..blue(),
        TalkerKey.httpRequest: AnsiPen()..yellow(),
        TalkerKey.httpError: AnsiPen()..xterm(208),
        TalkerKey.info: AnsiPen()..xterm(250),
        TalkerKey.debug: AnsiPen()..xterm(245),
        TalkerKey.warning: AnsiPen()..xterm(178),
        TalkerKey.error: AnsiPen()..xterm(203),
        TalkerKey.exception: AnsiPen()..xterm(203),
        TalkerKey.verbose: AnsiPen()..xterm(242),
        TalkerKey.critical: AnsiPen()..xterm(203),
        TalkerKey.route: AnsiPen()..xterm(139),
      },
    ),
  );
}
