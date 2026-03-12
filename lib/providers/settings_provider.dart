import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_settings.dart';
import '../services/storage_service.dart';

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier()
      : super(AppSettings(
          onboardingCompleted: false,
          socialMediaApps: const [],
          defaultMeditationMinutes: 10,
          soundEnabled: true,
          notificationsEnabled: true,
        )) {
    _load();
  }

  void _load() {
    state = StorageService.getSettings();
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingCompleted: true);
    await StorageService.saveSettings(state);
  }

  Future<void> setSoundEnabled(bool enabled) async {
    state = state.copyWith(soundEnabled: enabled);
    await StorageService.saveSettings(state);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await StorageService.saveSettings(state);
  }

  Future<void> setDefaultMeditationMinutes(int minutes) async {
    state = state.copyWith(defaultMeditationMinutes: minutes);
    await StorageService.saveSettings(state);
  }

  Future<void> addSocialMediaApp(String app) async {
    final apps = List<String>.from(state.socialMediaApps)..add(app);
    state = state.copyWith(socialMediaApps: apps);
    await StorageService.saveSettings(state);
  }

  Future<void> removeSocialMediaApp(String app) async {
    final apps = List<String>.from(state.socialMediaApps)..remove(app);
    state = state.copyWith(socialMediaApps: apps);
    await StorageService.saveSettings(state);
  }

  Future<void> resetData() async {
    await StorageService.clearAll();
    state = StorageService.getSettings();
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>(
  (ref) => SettingsNotifier(),
);
