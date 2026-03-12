import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/meditation_provider.dart';
import '../providers/usage_provider.dart';
import '../theme.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(meditationProvider).sessions;
    final usage = ref.watch(usageProvider).entries;

    // Merge and sort by date
    final items = <_HistoryItem>[
      ...sessions.map((s) => _HistoryItem(
            date: s.completedAt,
            title: s.type == 'timer' ? 'Timer Meditation' : 'Manual Entry',
            subtitle: s.note,
            minutes: s.durationMinutes,
            isDeposit: true,
          )),
      ...usage.map((u) => _HistoryItem(
            date: u.recordedAt,
            title: u.appName,
            subtitle: null,
            minutes: u.durationMinutes,
            isDeposit: false,
          )),
    ];
    items.sort((a, b) => b.date.compareTo(a.date));

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Text(
              'History',
              style: GoogleFonts.nunito(
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (items.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 64,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.2),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No activity yet',
                      style: GoogleFonts.nunito(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.4),
                      ),
                    ),
                    Text(
                      'Start meditating to see your history',
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.3),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return _HistoryTile(item: item);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _HistoryItem {
  final DateTime date;
  final String title;
  final String? subtitle;
  final double minutes;
  final bool isDeposit;

  _HistoryItem({
    required this.date,
    required this.title,
    this.subtitle,
    required this.minutes,
    required this.isDeposit,
  });
}

class _HistoryTile extends StatelessWidget {
  final _HistoryItem item;

  const _HistoryTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final color = item.isDeposit ? PeaceBankTheme.sage : PeaceBankTheme.coral;
    final sign = item.isDeposit ? '+' : '-';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              item.isDeposit
                  ? Icons.self_improvement_rounded
                  : Icons.phone_android_rounded,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: GoogleFonts.nunito(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _formatDate(item.date),
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.5),
                  ),
                ),
                if (item.subtitle != null)
                  Text(
                    item.subtitle!,
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.5),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            '$sign${item.minutes.toInt()} min',
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    final time =
        '${date.hour % 12 == 0 ? 12 : date.hour % 12}:${date.minute.toString().padLeft(2, '0')} ${date.hour >= 12 ? 'PM' : 'AM'}';

    if (dateOnly == today) return 'Today, $time';
    if (dateOnly == yesterday) return 'Yesterday, $time';
    return '${date.month}/${date.day}/${date.year}, $time';
  }
}
