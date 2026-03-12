import 'package:hive/hive.dart';

part 'peace_bank.g.dart';

@HiveType(typeId: 0)
class PeaceBankModel extends HiveObject {
  @HiveField(0)
  double balanceMinutes;

  @HiveField(1)
  double lifetimeMeditatedMinutes;

  @HiveField(2)
  double lifetimeUsedMinutes;

  @HiveField(3)
  DateTime lastUpdated;

  PeaceBankModel({
    required this.balanceMinutes,
    required this.lifetimeMeditatedMinutes,
    required this.lifetimeUsedMinutes,
    required this.lastUpdated,
  });

  PeaceBankModel copyWith({
    double? balanceMinutes,
    double? lifetimeMeditatedMinutes,
    double? lifetimeUsedMinutes,
    DateTime? lastUpdated,
  }) {
    return PeaceBankModel(
      balanceMinutes: balanceMinutes ?? this.balanceMinutes,
      lifetimeMeditatedMinutes:
          lifetimeMeditatedMinutes ?? this.lifetimeMeditatedMinutes,
      lifetimeUsedMinutes: lifetimeUsedMinutes ?? this.lifetimeUsedMinutes,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
