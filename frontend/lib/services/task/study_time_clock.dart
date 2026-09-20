/// 用单调时钟累计前台时长，暂停和上报均保留不足一秒的余量。
class StudyTimeClock {
  StudyTimeClock({Stopwatch? stopwatch}) : _watch = stopwatch ?? Stopwatch();

  final Stopwatch _watch;
  int _reportedSeconds = 0;

  void start() => _watch.start();
  void pause() => _watch.stop();

  int takeSeconds() {
    final elapsed = _watch.elapsed.inSeconds;
    final seconds = elapsed - _reportedSeconds;
    _reportedSeconds = elapsed;
    return seconds;
  }

  void reset() {
    _watch.stop();
    _watch.reset();
    _reportedSeconds = 0;
  }
}
