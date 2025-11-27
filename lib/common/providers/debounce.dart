import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/extensions/ref.dart';

part 'debounce.g.dart';

@riverpod
Future<T?> debounce<T>(
  Ref ref,
  T? value, {
  Duration duration = const Duration(milliseconds: 800),
}) async {
  await ref.debounce(duration);
  return value;
}
