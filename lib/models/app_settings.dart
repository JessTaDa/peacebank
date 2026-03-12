import 'package:hive/hive.dart';

part 'app_settings.g.dart';

@HiveType(typeId: 3)
class AppSettings extends HiveObject {
  @HiveField(0)
  bool onboardingCompleted;

  @HiveField(1)
  List<String> socialMediaApps;

  @HiveField(2)
  int defaultMeditationMinutes;

  @HiveField(3)
  bool soundEnabled;

  @HiveField(4)
  bool notificationsEnabled;

  AppSettings({
    required this.onboardingCompleted,
    required this.socialMediaApps,
    required this.defaultMeditationMinutes,
    required this.soundEnabled,
    required this.notificationsEnabled,
  });

  AppSettings copyWith({
    bool? onboardingCompleted,
    List<String>? socialMediaApps,
    int? defaultMeditationMinutes,
    bool? soundEnabled,
    bool? notificationsEnabled,
  }) {
    return AppSettings(
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      socialMediaApps: socialMediaApps ?? this.socialMediaApps,
      defaultMeditationMinutes:
          defaultMeditationMinutes ?? this.defaultMeditationMinutes,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}
