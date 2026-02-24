import 'package:talker_flutter/talker_flutter.dart';

/// 全局 Talker 实例，用于日志与异常展示（TalkerScreen、TalkerDioLogger 等会使用）
/// useConsoleLogs: false 表示不输出到调试控制台，仅在小虫子 UI 里查看。
final talker = TalkerFlutter.init(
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
