import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'simple_states.g.dart';

@riverpod
class SimpleState<T> extends _$SimpleState<T> {
  @override
  T? build(String id, {T? initialValue, bool alwaysUpdateState = false}) {
    return initialValue;
  }

  @override
  bool updateShouldNotify(T? previous, T? next) {
    return alwaysUpdateState ? true : super.updateShouldNotify(previous, next);
  }

  void set(T? value) {
    state = value;
  }

  // only for bool
  void toggle() {
    if (state is! bool) return;
    final boolValue = (state ?? false) as bool;
    state = !boolValue as T;
  }

  // only for int
  void increase() {
    if (state is! int) return;
    final intValue = (state ?? 0) as int;
    state = (intValue + 1) as T;
  }

  // only for int
  void decrease() {
    if (state is! int) return;
    final intValue = (state ?? 0) as int;
    state = (intValue - 1) as T;
  }
}

@riverpod
class SimpleStateT<T> extends _$SimpleStateT<T> {
  @override
  T build(
    String id, {
    required T initialValue,
    bool alwaysUpdateState = false,
  }) {
    return initialValue;
  }

  @override
  bool updateShouldNotify(T previous, T next) {
    return alwaysUpdateState ? true : super.updateShouldNotify(previous, next);
  }

  void set(T value) {
    state = value;
  }

  // only for bool
  void toggle() {
    if (state is! bool) return;
    final boolValue = state as bool;
    state = !boolValue as T;
  }

  // only for int
  void increase() {
    if (state is! int) return;
    final intValue = state as int;
    state = (intValue + 1) as T;
  }

  // only for int
  void decrease() {
    if (state is! int) return;
    final intValue = state as int;
    state = (intValue - 1) as T;
  }
}
