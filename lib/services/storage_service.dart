import 'package:hive_flutter/hive_flutter.dart';

import '../models/peace_bank.dart';
import '../models/meditation_session.dart';
import '../models/social_media_usage.dart';
import '../models/app_settings.dart';

class StorageService {
  static Box<PeaceBankModel> get _bankBox =>
      Hive.box<PeaceBankModel>('peaceBank');
  static Box<MeditationSession> get _sessionsBox =>
      Hive.box<MeditationSession>('sessions');
  static Box<SocialMediaUsage> get _usageBox =>
      Hive.box<SocialMediaUsage>('usage');
  static Box<AppSettings> get _settingsBox =>
      Hive.box<AppSettings>('settings');

  // Peace Bank
  static PeaceBankModel getBank() {
    return _bankBox.get('bank') ??
        PeaceBankModel(
          balanceMinutes: 0,
          lifetimeMeditatedMinutes: 0,
          lifetimeUsedMinutes: 0,
          lastUpdated: DateTime.now(),
        );
  }

  static Future<void> saveBank(PeaceBankModel bank) =>
      _bankBox.put('bank', bank);

  // Sessions
  static List<MeditationSession> getSessions() {
    final sessions = _sessionsBox.values.toList();
    sessions.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return sessions;
  }

  static Future<void> addSession(MeditationSession session) =>
      _sessionsBox.put(session.id, session);

  // Usage
  static List<SocialMediaUsage> getUsage() {
    final usage = _usageBox.values.toList();
    usage.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    return usage;
  }

  static Future<void> addUsage(SocialMediaUsage usage) =>
      _usageBox.put(usage.id, usage);

  // Settings
  static AppSettings getSettings() {
    return _settingsBox.get('settings') ??
        AppSettings(
          onboardingCompleted: false,
          socialMediaApps: [
            'Instagram',
            'TikTok',
            'X',
            'YouTube',
            'Facebook',
            'Snapchat',
            'Reddit',
          ],
          defaultMeditationMinutes: 10,
          soundEnabled: true,
          notificationsEnabled: true,
        );
  }

  static Future<void> saveSettings(AppSettings settings) =>
      _settingsBox.put('settings', settings);

  // Clear all data
  static Future<void> clearAll() async {
    await _bankBox.clear();
    await _sessionsBox.clear();
    await _usageBox.clear();
  }
}
