import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/peace_bank_provider.dart';
import '../providers/meditation_provider.dart';
import '../providers/usage_provider.dart';
import '../theme.dart';
import '../widgets/balance_card.dart';
import '../widgets/usage_entry_sheet.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bankState = ref.watch(peaceBankProvider);
    final meditationState = ref.watch(meditationProvider);
    final usageState = ref.watch(usageProvider);

    final todayMeditated = _todayMeditated(meditationState.sessions);
    final todayUsed = usageState.todayTotal;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good ${_greeting()}',
              style: GoogleFonts.nunito(
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 24),

            // Balance Card
            BalanceCard(bankState: bankState),
            const SizedBox(height: 24),

            // Daily Summary
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SummaryItem(
                      label: 'Meditated',
                      value: '${todayMeditated.toInt()} min',
                      color: PeaceBankTheme.sage,
                      icon: Icons.self_improvement_rounded,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                  Expanded(
                    child: _SummaryItem(
                      label: 'Used',
                      value: '${todayUsed.toInt()} min',
                      color: PeaceBankTheme.coral,
                      icon: Icons.phone_android_rounded,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.go('/meditate'),
                icon: const Icon(Icons.self_improvement_rounded),
                label: const Text('Start Meditating'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    builder: (_) => const UsageEntrySheet(),
                  );
                },
                icon: const Icon(Icons.phone_android_rounded),
                label: const Text('Log Social Media Use'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: PeaceBankTheme.coral,
                  side: const BorderSide(color: PeaceBankTheme.coral),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),

            // Empty state prompt
            if (bankState.status == BankStatus.empty) ...[
              const SizedBox(height: 32),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: PeaceBankTheme.coral.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: PeaceBankTheme.coral.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.self_improvement_rounded,
                      size: 48,
                      color: PeaceBankTheme.coral,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Your Peace Bank is empty',
                      style: GoogleFonts.nunito(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: PeaceBankTheme.coral,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Take a moment to meditate and refill your balance.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }

  double _todayMeditated(List sessions) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return sessions
        .where((s) => s.completedAt.isAfter(today))
        .fold(0.0, (sum, s) => sum + s.durationMinutes);
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.nunito(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.nunito(
            fontSize: 13,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}
