import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/peace_bank.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

enum BankStatus { abundant, moderate, low, empty }

class PeaceBankState {
  final double balanceMinutes;
  final double lifetimeMeditatedMinutes;
  final double lifetimeUsedMinutes;
  final DateTime lastUpdated;

  const PeaceBankState({
    required this.balanceMinutes,
    required this.lifetimeMeditatedMinutes,
    required this.lifetimeUsedMinutes,
    required this.lastUpdated,
  });

  BankStatus get status {
    if (balanceMinutes > 30) return BankStatus.abundant;
    if (balanceMinutes > 10) return BankStatus.moderate;
    if (balanceMinutes > 0) return BankStatus.low;
    return BankStatus.empty;
  }

  PeaceBankState copyWith({
    double? balanceMinutes,
    double? lifetimeMeditatedMinutes,
    double? lifetimeUsedMinutes,
    DateTime? lastUpdated,
  }) {
    return PeaceBankState(
      balanceMinutes: balanceMinutes ?? this.balanceMinutes,
      lifetimeMeditatedMinutes:
          lifetimeMeditatedMinutes ?? this.lifetimeMeditatedMinutes,
      lifetimeUsedMinutes: lifetimeUsedMinutes ?? this.lifetimeUsedMinutes,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class PeaceBankNotifier extends StateNotifier<PeaceBankState> {
  PeaceBankNotifier()
      : super(PeaceBankState(
          balanceMinutes: 0,
          lifetimeMeditatedMinutes: 0,
          lifetimeUsedMinutes: 0,
          lastUpdated: DateTime.now(),
        )) {
    _load();
  }

  void _load() {
    final bank = StorageService.getBank();
    state = PeaceBankState(
      balanceMinutes: bank.balanceMinutes,
      lifetimeMeditatedMinutes: bank.lifetimeMeditatedMinutes,
      lifetimeUsedMinutes: bank.lifetimeUsedMinutes,
      lastUpdated: bank.lastUpdated,
    );
  }

  Future<void> deposit(double minutes) async {
    state = state.copyWith(
      balanceMinutes: state.balanceMinutes + minutes,
      lifetimeMeditatedMinutes: state.lifetimeMeditatedMinutes + minutes,
      lastUpdated: DateTime.now(),
    );
    await _save();
  }

  Future<void> withdraw(double minutes) async {
    final newBalance =
        (state.balanceMinutes - minutes).clamp(0.0, double.infinity);
    state = state.copyWith(
      balanceMinutes: newBalance,
      lifetimeUsedMinutes: state.lifetimeUsedMinutes + minutes,
      lastUpdated: DateTime.now(),
    );
    await _save();

    if (newBalance <= 5 && newBalance > 0) {
      await NotificationService.showLowBalance();
    } else if (newBalance <= 0) {
      await NotificationService.showEmptyBalance();
    }
  }

  Future<void> _save() async {
    final bank = PeaceBankModel(
      balanceMinutes: state.balanceMinutes,
      lifetimeMeditatedMinutes: state.lifetimeMeditatedMinutes,
      lifetimeUsedMinutes: state.lifetimeUsedMinutes,
      lastUpdated: state.lastUpdated,
    );
    await StorageService.saveBank(bank);
  }
}

final peaceBankProvider =
    StateNotifierProvider<PeaceBankNotifier, PeaceBankState>(
  (ref) => PeaceBankNotifier(),
);
