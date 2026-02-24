import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../utils/constants.dart';
import 'shared_preferences.dart';

part 'app_env.g.dart';

const _validEnvs = ['dev', 'uat', 'prod'];

@riverpod
class CurrentEnv extends _$CurrentEnv {
  @override
  String build() {
    final prefs = ref.read(sharedPrefsProvider);
    final saved = prefs.currentEnv;
    if (saved != null && _validEnvs.contains(saved)) return saved;
    return buildEnv;
  }

  void set(String value) {
    state = value;
    unawaited(ref.read(sharedPrefsProvider).setCurrentEnv(value));
  }
}

@riverpod
class TalkerEnabled extends _$TalkerEnabled {
  @override
  bool build() {
    return ref.read(sharedPrefsProvider).talkerEnabled;
  }

  void set(bool value) {
    state = value;
    unawaited(ref.read(sharedPrefsProvider).setTalkerEnabled(value));
  }
}

@riverpod
String baseUrl(Ref ref) {
  return apiBaseUrlForEnv(ref.watch(currentEnvProvider));
}

@riverpod
String h5DocBaseURL(Ref ref) {
  return h5DocBaseUrlForEnv(ref.watch(currentEnvProvider));
}
