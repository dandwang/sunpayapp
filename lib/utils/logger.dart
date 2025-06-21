import 'package:flutter_riverpod/flutter_riverpod.dart' show Ref;
import 'package:logger/logger.dart';

final logger = Logger(
  // level: Level.info,
  printer: PrettyPrinter(
    methodCount: 0,
    noBoxingByDefault: true,
    // lineLength: stdout.terminalColumns,
    // colors: stdout.supportsAnsiEscapes,
  ),
);

const _len = 1;
void logRef(Ref ref, dynamic message) {
  ref.onDispose(() {
    logDispose(message);
  });
  logInit(message);
}

void logInit(dynamic message) =>
    logger.d('${"+" * _len} $message ${"+" * _len}');
void logDispose(dynamic message) =>
    logger.d('${"-" * _len} $message ${"-" * _len}');
