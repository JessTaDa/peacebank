import 'dart:async';

enum TimerStatus { idle, running, paused, completed }

class MeditationTimerService {
  Timer? _timer;
  final _controller = StreamController<int>.broadcast();
  final _statusController = StreamController<TimerStatus>.broadcast();

  int _targetSeconds = 0;
  int _elapsedSeconds = 0;
  TimerStatus _status = TimerStatus.idle;

  Stream<int> get elapsedStream => _controller.stream;
  Stream<TimerStatus> get statusStream => _statusController.stream;

  int get targetSeconds => _targetSeconds;
  int get elapsedSeconds => _elapsedSeconds;
  int get remainingSeconds => _targetSeconds - _elapsedSeconds;
  TimerStatus get status => _status;
  double get progress =>
      _targetSeconds > 0 ? _elapsedSeconds / _targetSeconds : 0;

  void setDuration(int minutes) {
    _targetSeconds = minutes * 60;
    _elapsedSeconds = 0;
    _setStatus(TimerStatus.idle);
  }

  void start() {
    if (_targetSeconds <= 0) return;
    _setStatus(TimerStatus.running);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void pause() {
    _timer?.cancel();
    _setStatus(TimerStatus.paused);
  }

  void resume() {
    _setStatus(TimerStatus.running);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void stop() {
    _timer?.cancel();
    _elapsedSeconds = 0;
    _controller.add(0);
    _setStatus(TimerStatus.idle);
  }

  void _tick() {
    _elapsedSeconds++;
    _controller.add(_elapsedSeconds);
    if (_elapsedSeconds >= _targetSeconds) {
      _timer?.cancel();
      _setStatus(TimerStatus.completed);
    }
  }

  void _setStatus(TimerStatus status) {
    _status = status;
    _statusController.add(status);
  }

  void dispose() {
    _timer?.cancel();
    _controller.close();
    _statusController.close();
  }
}
