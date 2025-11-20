/// Delay throwing exception in [future].
/// In some situations, we don't want program breaks on exceptions.
/// LoadMore, for example, should be completed normally.
/// After completion, then throw exception if any.
/// Or UI will stuck on loading state.
Future<void> delayThrowingException<T>(Future<void> Function() future) async {
  try {
    await future();
  } catch (e) {
    Future(() => throw (e));
  }
}

T passThrough<T>(T arg) => arg;
