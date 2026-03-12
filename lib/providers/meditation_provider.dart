import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/meditation_session.dart';
import '../services/meditation_timer_service.dart';
import '../services/storage_service.dart';
import 'peace_bank_provider.dart';

class MeditationState {
  final TimerStatus status;
  final int targetSeconds;
  final int elapsedSeconds;
  final List<MeditationSession> sessions;

  const MeditationState({
    this.status = TimerStatus.idle,
    this.targetSeconds = 600,
    this.elapsedSeconds = 0,
    this.sessions = const [],
  });

  double get progress =>
      targetSeconds > 0 ? elapsedSeconds / targetSeconds : 0;
  int get remainingSeconds => targetSeconds - elapsedSeconds;

  String get remainingFormatted {
    final remaining = remainingSeconds.clamp(0, targetSeconds);
    final minutes = remaining ~/ 60;
    final seconds = remaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  MeditationState copyWith({
    TimerStatus? status,
    int? targetSeconds,
    int? elapsedSeconds,
    List<MeditationSession>? sessions,
  }) {
    return MeditationState(
      status: status ?? this.status,
      targetSeconds: targetSeconds ?? this.targetSeconds,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      sessions: sessions ?? this.sessions,
    );
  }
}

class MeditationNotifier extends StateNotifier<MeditationState> {
  final Ref _ref;
  final _timerService = MeditationTimerService();
  StreamSubscription<int>? _elapsedSub;
  StreamSubscription<TimerStatus>? _statusSub;
  DateTime? _sessionStartedAt;

  MeditationNotifier(this._ref) : super(const MeditationState()) {
    _loadSessions();
    _elapsedSub = _timerService.elapsedStream.listen((elapsed) {
      state = state.copyWith(elapsedSeconds: elapsed);
    });
    _statusSub = _timerService.statusStream.listen((status) {
      state = state.copyWith(status: status);
      if (status == TimerStatus.completed) {
        _onComplete();
      }
    });
  }

  void _loadSessions() {
    state = state.copyWith(sessions: StorageService.getSessions());
  }

  void setDuration(int minutes) {
    _timerService.setDuration(minutes);
    state = state.copyWith(
      targetSeconds: minutes * 60,
      elapsedSeconds: 0,
      status: TimerStatus.idle,
    );
  }

  void start() {
    _sessionStartedAt = DateTime.now();
    _timerService.start();
  }

  void pause() => _timerService.pause();
  void resume() => _timerService.resume();

  void stop() {
    _timerService.stop();
    _sessionStartedAt = null;
    state = state.copyWith(elapsedSeconds: 0, status: TimerStatus.idle);
  }

  Future<void> _onComplete() async {
    final minutes = state.targetSeconds / 60.0;
    final now = DateTime.now();
    final session = MeditationSession(
      id: const Uuid().v4(),
      durationMinutes: minutes,
      startedAt: _sessionStartedAt ?? now.subtract(Duration(seconds: state.targetSeconds)),
      completedAt: now,
      type: 'timer',
    );

    await StorageService.addSession(session);
    await _ref.read(peaceBankProvider.notifier).deposit(minutes);
    _loadSessions();
  }

  Future<void> addManualEntry({
    required double durationMinutes,
    required DateTime date,
    String? note,
  }) async {
    final session = MeditationSession(
      id: const Uuid().v4(),
      durationMinutes: durationMinutes,
      startedAt: date,
      completedAt: date.add(Duration(minutes: durationMinutes.toInt())),
      type: 'manual',
      note: note,
    );

    await StorageService.addSession(session);
    await _ref.read(peaceBankProvider.notifier).deposit(durationMinutes);
    _loadSessions();
  }

  void resetTimer() {
    _timerService.stop();
    _sessionStartedAt = null;
    state = state.copyWith(
      elapsedSeconds: 0,
      status: TimerStatus.idle,
    );
  }

  @override
  void dispose() {
    _elapsedSub?.cancel();
    _statusSub?.cancel();
    _timerService.dispose();
    super.dispose();
  }
}

final meditationProvider =
    StateNotifierProvider<MeditationNotifier, MeditationState>(
  (ref) => MeditationNotifier(ref),
);
