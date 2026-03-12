import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/social_media_usage.dart';
import '../services/storage_service.dart';
import 'peace_bank_provider.dart';

class UsageState {
  final List<SocialMediaUsage> entries;

  const UsageState({this.entries = const []});

  double get todayTotal {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return entries
        .where((e) => e.recordedAt.isAfter(today))
        .fold(0.0, (sum, e) => sum + e.durationMinutes);
  }

  UsageState copyWith({List<SocialMediaUsage>? entries}) {
    return UsageState(entries: entries ?? this.entries);
  }
}

class UsageNotifier extends StateNotifier<UsageState> {
  final Ref _ref;

  UsageNotifier(this._ref) : super(const UsageState()) {
    _load();
  }

  void _load() {
    state = state.copyWith(entries: StorageService.getUsage());
  }

  Future<void> logUsage({
    required String appName,
    required double durationMinutes,
  }) async {
    final usage = SocialMediaUsage(
      id: const Uuid().v4(),
      appName: appName,
      durationMinutes: durationMinutes,
      recordedAt: DateTime.now(),
    );

    await StorageService.addUsage(usage);
    await _ref.read(peaceBankProvider.notifier).withdraw(durationMinutes);
    _load();
  }
}

final usageProvider = StateNotifierProvider<UsageNotifier, UsageState>(
  (ref) => UsageNotifier(ref),
);
