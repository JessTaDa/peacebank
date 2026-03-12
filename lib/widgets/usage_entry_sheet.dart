import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/usage_provider.dart';
import '../providers/settings_provider.dart';
import '../theme.dart';

class UsageEntrySheet extends ConsumerStatefulWidget {
  const UsageEntrySheet({super.key});

  @override
  ConsumerState<UsageEntrySheet> createState() => _UsageEntrySheetState();
}

class _UsageEntrySheetState extends ConsumerState<UsageEntrySheet> {
  String? _selectedApp;
  double _minutes = 5;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Log Social Media Use',
            style: GoogleFonts.nunito(
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Which app?',
            style: GoogleFonts.nunito(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: settings.socialMediaApps.map((app) {
              final isSelected = app == _selectedApp;
              return GestureDetector(
                onTap: () => setState(() => _selectedApp = app),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? PeaceBankTheme.skyBlue
                        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? PeaceBankTheme.skyBlue
                          : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Text(
                    app,
                    style: GoogleFonts.nunito(
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text(
            'How long? ${_minutes.toInt()} minutes',
            style: GoogleFonts.nunito(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          Slider(
            value: _minutes,
            min: 1,
            max: 120,
            divisions: 119,
            activeColor: PeaceBankTheme.coral,
            onChanged: (v) => setState(() => _minutes = v),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedApp == null
                  ? null
                  : () {
                      ref.read(usageProvider.notifier).logUsage(
                            appName: _selectedApp!,
                            durationMinutes: _minutes,
                          );
                      Navigator.of(context).pop();
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: PeaceBankTheme.coral,
              ),
              child: Text(
                'Withdraw ${_minutes.toInt()} minutes',
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
