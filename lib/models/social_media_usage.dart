import 'package:hive/hive.dart';

part 'social_media_usage.g.dart';

@HiveType(typeId: 2)
class SocialMediaUsage extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String appName;

  @HiveField(2)
  double durationMinutes;

  @HiveField(3)
  DateTime recordedAt;

  SocialMediaUsage({
    required this.id,
    required this.appName,
    required this.durationMinutes,
    required this.recordedAt,
  });
}
