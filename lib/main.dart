import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/peace_bank.dart';
import 'models/meditation_session.dart';
import 'models/social_media_usage.dart';
import 'models/app_settings.dart';
import 'services/notification_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(PeaceBankModelAdapter());
  Hive.registerAdapter(MeditationSessionAdapter());
  Hive.registerAdapter(SocialMediaUsageAdapter());
  Hive.registerAdapter(AppSettingsAdapter());

  await Hive.openBox<PeaceBankModel>('peaceBank');
  await Hive.openBox<MeditationSession>('sessions');
  await Hive.openBox<SocialMediaUsage>('usage');
  await Hive.openBox<AppSettings>('settings');

  await NotificationService.initialize();

  runApp(const ProviderScope(child: PeaceBankApp()));
}
