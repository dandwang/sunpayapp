extension IterableExtension<T> on Iterable<T> {
  Iterable<T> superJoin(T separator) {
    final it = iterator;
    if (!it.moveNext()) return [];

    final list = [it.current];
    while (it.moveNext()) {
      list..add(separator)..add(it.current);
    }
    return list;
  }
}