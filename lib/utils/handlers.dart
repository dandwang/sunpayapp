/// Defer to throw exceptions in [future].
/// In some situations, we don't want program breaks on exceptions.
/// LoadMore, for example, should be completed normally. 
/// After completion, then throw exception if any.
/// Or UI will stay on loading state.
Future<void> deferToThrowException<T>(Future<void> Function() future) async {
  try {
    await future();
  } catch (e) {
    Future(() => throw (e));
  }
}
