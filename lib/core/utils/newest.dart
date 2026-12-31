/// Work that takes a while and is asked for again before it is done. Only the
/// answer to the newest call counts: an older one that comes in late would put
/// back what was true before.
class Newest {
  int _calls = 0;

  Future<void> run<T>(
    Future<T> Function() work,
    void Function(T answer) done,
  ) async {
    final call = ++_calls;
    final answer = await work();
    if (call == _calls) done(answer);
  }
}
