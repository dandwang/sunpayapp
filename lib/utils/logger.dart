import 'package:flutter_riverpod/flutter_riverpod.dart' show Ref;
import 'package:logger/logger.dart';

final logger = Logger(
  printer: PrettyPrinter(
    methodCount: 0,
    noBoxingByDefault: true,
    // lineLength: stdout.terminalColumns,
    // colors: stdout.supportsAnsiEscapes,
  ),
  level: Level.debug,
  // level: Level.debug,
);

const _len = 20;
void logRef(Ref ref, dynamic message) {
  ref.onDispose(() {
    logDispose(message);
  });
  logInit(message);
}

void logInit(dynamic message) =>
    logger.i('${"+" * _len} $message ${"+" * _len}');
void logDispose(dynamic message) =>
    logger.i('${"-" * _len} $message ${"-" * _len}');
