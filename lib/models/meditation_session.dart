import 'package:hive/hive.dart';

part 'meditation_session.g.dart';

@HiveType(typeId: 1)
class MeditationSession extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  double durationMinutes;

  @HiveField(2)
  DateTime startedAt;

  @HiveField(3)
  DateTime completedAt;

  @HiveField(4)
  String type; // 'timer' or 'manual'

  @HiveField(5)
  String? note;

  MeditationSession({
    required this.id,
    required this.durationMinutes,
    required this.startedAt,
    required this.completedAt,
    required this.type,
    this.note,
  });
}
