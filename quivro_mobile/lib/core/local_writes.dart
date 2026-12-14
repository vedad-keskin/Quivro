/// Serializes local writes and retries failed snapshots before a Play restart.
class LocalWrites {
  // ponytail: app-wide queue; split by storage key if write volume becomes a bottleneck.
  static Future<void>? _tail;
  static final _failed = <String, Future<bool> Function()>{};

  static Future<void> run(String key, Future<bool> Function() write) {
    Future<void> perform() async {
      if (!await write()) throw StateError('Could not save $key');
    }

    final previous = _tail;
    final result = previous == null
        ? Future.sync(perform)
        : previous.then((_) => perform());
    late final Future<void> tail;
    tail = result.then(
      (_) {
        _failed.remove(key);
        if (identical(_tail, tail)) _tail = null;
      },
      onError: (Object error, StackTrace stack) {
        _failed[key] = write;
        if (identical(_tail, tail)) _tail = null;
      },
    );
    _tail = tail;
    return result;
  }

  static Future<void> flush() async {
    await _tail;
    for (final entry in Map.of(_failed).entries) {
      await run(entry.key, entry.value);
    }
    await _tail;
  }
}
