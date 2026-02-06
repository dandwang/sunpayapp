import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../common/providers/values.dart';
import 'shared_preferences.dart';

part 'simples.g.dart';

enum SimpleValueType {
  shouldReloadWebView;

  String get id => '$runtimeType.$name';
}

final shouldReloadWebViewProvider = valueProvider<bool>(
  SimpleValueType.shouldReloadWebView.id,
  initialValue: false,
);

@riverpod
class IsNewOnLife extends _$IsNewOnLife {
  @override
  bool build() {
    final sharedPrefs = ref.watch(sharedPrefsProvider);
    return sharedPrefs.isLifeNew;
  }

  void read() {
    ref.read(sharedPrefsProvider).setIsLifeNew(false);
    state = false;
  }
}
