import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/settings_provider.dart';
import '../providers/peace_bank_provider.dart';
import '../services/notification_service.dart';
import '../theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);
    final bankState = ref.watch(peaceBankProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings',
              style: GoogleFonts.nunito(
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 24),

            // Lifetime Stats
            _SectionHeader(title: 'Lifetime Stats'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _StatRow(
                    label: 'Total Meditated',
                    value:
                        '${bankState.lifetimeMeditatedMinutes.toInt()} minutes',
                  ),
                  const Divider(height: 24),
                  _StatRow(
                    label: 'Total Used',
                    value: '${bankState.lifetimeUsedMinutes.toInt()} minutes',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Meditation Preferences
            _SectionHeader(title: 'Meditation'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _SettingRow(
                    label: 'Default Duration',
                    trailing: DropdownButton<int>(
                      value: settings.defaultMeditationMinutes,
                      underline: const SizedBox(),
                      items: [5, 10, 15, 20, 30]
                          .map((m) => DropdownMenuItem(
                                value: m,
                                child: Text('$m min',
                                    style: GoogleFonts.nunito()),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          settingsNotifier.setDefaultMeditationMinutes(v);
                        }
                      },
                    ),
                  ),
                  const Divider(height: 24),
                  _SettingRow(
                    label: 'Sound',
                    trailing: Switch(
                      value: settings.soundEnabled,
                      activeColor: PeaceBankTheme.sage,
                      onChanged: (v) => settingsNotifier.setSoundEnabled(v),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Notifications
            _SectionHeader(title: 'Notifications'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: _SettingRow(
                label: 'Low Balance Alerts',
                trailing: Switch(
                  value: settings.notificationsEnabled,
                  activeColor: PeaceBankTheme.sage,
                  onChanged: (v) async {
                    if (v) await NotificationService.requestPermissions();
                    settingsNotifier.setNotificationsEnabled(v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Social Media Apps
            _SectionHeader(title: 'Social Media Apps'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  ...settings.socialMediaApps.map(
                    (app) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(app, style: GoogleFonts.nunito(fontSize: 15)),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () =>
                                settingsNotifier.removeSocialMediaApp(app),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () => _showAddAppDialog(context, settingsNotifier),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add App'),
                      style: TextButton.styleFrom(
                        foregroundColor: PeaceBankTheme.sage,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Screen Time (Future)
            _SectionHeader(title: 'Screen Time Integration'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_rounded,
                      color: PeaceBankTheme.skyBlue, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Automatic tracking coming soon. Currently using honor system.',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Reset Data
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _showResetDialog(context, ref),
                style: OutlinedButton.styleFrom(
                  foregroundColor: PeaceBankTheme.coral,
                  side: const BorderSide(color: PeaceBankTheme.coral),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Reset All Data'),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showAddAppDialog(BuildContext context, SettingsNotifier notifier) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Add App', style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'App name',
            hintStyle: GoogleFonts.nunito(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                notifier.addSocialMediaApp(controller.text.trim());
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Reset All Data?',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
        content: Text(
          'This will permanently delete all your meditation sessions, usage logs, and reset your Peace Bank balance to 0.',
          style: GoogleFonts.nunito(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(settingsProvider.notifier).resetData();
              Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(foregroundColor: PeaceBankTheme.coral),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
        letterSpacing: 0.5,
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String label;
  final Widget trailing;
  const _SettingRow({required this.label, required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: GoogleFonts.nunito(fontSize: 15)),
        ),
        trailing,
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: GoogleFonts.nunito(fontSize: 15)),
        ),
        Text(
          value,
          style: GoogleFonts.nunito(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
