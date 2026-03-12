import 'package:flutter_test/flutter_test.dart';
import 'package:peace_bank/providers/peace_bank_provider.dart';

void main() {
  group('PeaceBankState', () {
    test('status is empty when balance is 0', () {
      final state = PeaceBankState(
        balanceMinutes: 0,
        lifetimeMeditatedMinutes: 0,
        lifetimeUsedMinutes: 0,
        lastUpdated: DateTime.now(),
      );
      expect(state.status, BankStatus.empty);
    });

    test('status is low when balance is between 0 and 10', () {
      final state = PeaceBankState(
        balanceMinutes: 5,
        lifetimeMeditatedMinutes: 5,
        lifetimeUsedMinutes: 0,
        lastUpdated: DateTime.now(),
      );
      expect(state.status, BankStatus.low);
    });

    test('status is moderate when balance is between 10 and 30', () {
      final state = PeaceBankState(
        balanceMinutes: 20,
        lifetimeMeditatedMinutes: 20,
        lifetimeUsedMinutes: 0,
        lastUpdated: DateTime.now(),
      );
      expect(state.status, BankStatus.moderate);
    });

    test('status is abundant when balance is above 30', () {
      final state = PeaceBankState(
        balanceMinutes: 45,
        lifetimeMeditatedMinutes: 45,
        lifetimeUsedMinutes: 0,
        lastUpdated: DateTime.now(),
      );
      expect(state.status, BankStatus.abundant);
    });

    test('copyWith preserves unchanged fields', () {
      final state = PeaceBankState(
        balanceMinutes: 10,
        lifetimeMeditatedMinutes: 20,
        lifetimeUsedMinutes: 5,
        lastUpdated: DateTime(2026, 1, 1),
      );
      final updated = state.copyWith(balanceMinutes: 15);
      expect(updated.balanceMinutes, 15);
      expect(updated.lifetimeMeditatedMinutes, 20);
      expect(updated.lifetimeUsedMinutes, 5);
    });

    test('deposit increases balance and lifetime meditated', () {
      final state = PeaceBankState(
        balanceMinutes: 10,
        lifetimeMeditatedMinutes: 10,
        lifetimeUsedMinutes: 0,
        lastUpdated: DateTime.now(),
      );
      // Simulate deposit
      final deposited = state.copyWith(
        balanceMinutes: state.balanceMinutes + 5,
        lifetimeMeditatedMinutes: state.lifetimeMeditatedMinutes + 5,
      );
      expect(deposited.balanceMinutes, 15);
      expect(deposited.lifetimeMeditatedMinutes, 15);
    });

    test('withdraw decreases balance and floors at 0', () {
      final state = PeaceBankState(
        balanceMinutes: 3,
        lifetimeMeditatedMinutes: 10,
        lifetimeUsedMinutes: 7,
        lastUpdated: DateTime.now(),
      );
      // Simulate withdraw of more than balance
      final newBalance =
          (state.balanceMinutes - 5).clamp(0.0, double.infinity);
      final withdrawn = state.copyWith(
        balanceMinutes: newBalance,
        lifetimeUsedMinutes: state.lifetimeUsedMinutes + 5,
      );
      expect(withdrawn.balanceMinutes, 0);
      expect(withdrawn.lifetimeUsedMinutes, 12);
    });

    test('lifetime stats accumulate correctly', () {
      var state = PeaceBankState(
        balanceMinutes: 0,
        lifetimeMeditatedMinutes: 0,
        lifetimeUsedMinutes: 0,
        lastUpdated: DateTime.now(),
      );

      // Deposit 10
      state = state.copyWith(
        balanceMinutes: state.balanceMinutes + 10,
        lifetimeMeditatedMinutes: state.lifetimeMeditatedMinutes + 10,
      );
      // Withdraw 3
      state = state.copyWith(
        balanceMinutes: (state.balanceMinutes - 3).clamp(0.0, double.infinity),
        lifetimeUsedMinutes: state.lifetimeUsedMinutes + 3,
      );
      // Deposit 5
      state = state.copyWith(
        balanceMinutes: state.balanceMinutes + 5,
        lifetimeMeditatedMinutes: state.lifetimeMeditatedMinutes + 5,
      );

      expect(state.balanceMinutes, 12); // 0 + 10 - 3 + 5
      expect(state.lifetimeMeditatedMinutes, 15); // 10 + 5
      expect(state.lifetimeUsedMinutes, 3);
    });
  });
}
