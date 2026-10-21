import 'package:flutter_test/flutter_test.dart';
import 'package:xiaohua_class/services/task/study_time_clock.dart';

class TestStopwatch extends Stopwatch {
  Duration time = Duration.zero;
  bool running = false;

  void advance(Duration duration) {
    if (running) time += duration;
  }

  @override
  Duration get elapsed => time;
  @override
  void start() => running = true;
  @override
  void stop() => running = false;
  @override
  void reset() => time = Duration.zero;
}

void main() {
  test('short sessions and fractional seconds accumulate without loss', () {
    final watch = TestStopwatch();
    final clock = StudyTimeClock(stopwatch: watch);
    var reported = 0;
    for (var i = 0; i < 100; i++) {
      clock.start();
      watch.advance(const Duration(milliseconds: 9500));
      clock.pause();
      reported += clock.takeSeconds();
    }
    expect(reported, 950);
  });

  test('pause excludes background time and repeated reports count once', () {
    final watch = TestStopwatch();
    final clock = StudyTimeClock(stopwatch: watch)..start();
    watch.advance(const Duration(seconds: 60));
    expect(clock.takeSeconds(), 60);
    clock.pause();
    clock.pause();
    watch.advance(const Duration(hours: 2));
    expect(clock.takeSeconds(), 0);
    clock.start();
    watch.advance(const Duration(seconds: 8));
    expect(clock.takeSeconds(), 8);
    expect(clock.takeSeconds(), 0);
  });

  test('account changes clear the previous session and its remainder', () {
    final watch = TestStopwatch();
    final clock = StudyTimeClock(stopwatch: watch)..start();
    watch.advance(const Duration(milliseconds: 5900));
    clock.reset();
    clock.start();
    watch.advance(const Duration(milliseconds: 1200));
    expect(clock.takeSeconds(), 1);
  });
}
