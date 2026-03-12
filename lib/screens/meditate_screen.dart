import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../providers/meditation_provider.dart';
import '../services/meditation_timer_service.dart';
import '../theme.dart';
import '../widgets/timer_display.dart';
import '../widgets/duration_selector.dart';

class MeditateScreen extends ConsumerStatefulWidget {
  const MeditateScreen({super.key});

  @override
  ConsumerState<MeditateScreen> createState() => _MeditateScreenState();
}

class _MeditateScreenState extends ConsumerState<MeditateScreen> {
  int _selectedMinutes = 10;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Text(
                'Meditate',
                style: GoogleFonts.nunito(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TabBar(
              labelColor: PeaceBankTheme.charcoal,
              unselectedLabelColor:
                  Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              indicatorColor: PeaceBankTheme.sage,
              labelStyle: GoogleFonts.nunito(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
              tabs: const [
                Tab(text: 'Timer'),
                Tab(text: 'Manual Entry'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _TimerTab(
                    selectedMinutes: _selectedMinutes,
                    onDurationChanged: (m) =>
                        setState(() => _selectedMinutes = m),
                  ),
                  const _ManualEntryTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerTab extends ConsumerWidget {
  final int selectedMinutes;
  final ValueChanged<int> onDurationChanged;

  const _TimerTab({
    required this.selectedMinutes,
    required this.onDurationChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(meditationProvider);
    final notifier = ref.read(meditationProvider.notifier);
    final isIdle = state.status == TimerStatus.idle;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 16),

          // Duration selector (only when idle)
          if (isIdle) ...[
            DurationSelector(
              selected: selectedMinutes,
              onSelected: (d) {
                onDurationChanged(d);
                notifier.setDuration(d);
              },
            ),
            const SizedBox(height: 40),
          ],

          // Timer display
          TimerDisplay(
            timeText: state.status == TimerStatus.idle
                ? '${selectedMinutes.toString().padLeft(2, '0')}:00'
                : state.remainingFormatted,
            progress: state.progress,
            isRunning: state.status == TimerStatus.running,
          ),
          const SizedBox(height: 40),

          // Controls
          if (state.status == TimerStatus.completed) ...[
            Icon(
              Icons.check_circle_rounded,
              size: 64,
              color: PeaceBankTheme.sage,
            ),
            const SizedBox(height: 16),
            Text(
              'Session Complete!',
              style: GoogleFonts.nunito(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: PeaceBankTheme.sage,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '+${(state.targetSeconds / 60).toInt()} minutes added to your Peace Bank',
              style: GoogleFonts.nunito(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                notifier.resetTimer();
                WakelockPlus.disable();
              },
              child: const Text('Done'),
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (state.status == TimerStatus.running ||
                    state.status == TimerStatus.paused) ...[
                  // Stop button
                  IconButton(
                    onPressed: () {
                      notifier.stop();
                      WakelockPlus.disable();
                    },
                    icon: const Icon(Icons.stop_rounded),
                    iconSize: 40,
                    style: IconButton.styleFrom(
                      backgroundColor: PeaceBankTheme.coral.withValues(alpha: 0.15),
                      foregroundColor: PeaceBankTheme.coral,
                    ),
                  ),
                  const SizedBox(width: 24),
                ],

                // Main button (start/pause/resume)
                SizedBox(
                  width: 80,
                  height: 80,
                  child: ElevatedButton(
                    onPressed: () {
                      switch (state.status) {
                        case TimerStatus.idle:
                          notifier.setDuration(selectedMinutes);
                          notifier.start();
                          WakelockPlus.enable();
                          break;
                        case TimerStatus.running:
                          notifier.pause();
                          break;
                        case TimerStatus.paused:
                          notifier.resume();
                          break;
                        case TimerStatus.completed:
                          break;
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: EdgeInsets.zero,
                    ),
                    child: Icon(
                      state.status == TimerStatus.running
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 40,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ManualEntryTab extends ConsumerStatefulWidget {
  const _ManualEntryTab();

  @override
  ConsumerState<_ManualEntryTab> createState() => _ManualEntryTabState();
}

class _ManualEntryTabState extends ConsumerState<_ManualEntryTab> {
  double _duration = 10;
  DateTime _date = DateTime.now();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Duration: ${_duration.toInt()} minutes',
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          Slider(
            value: _duration,
            min: 1,
            max: 120,
            divisions: 119,
            activeColor: PeaceBankTheme.sage,
            onChanged: (v) => setState(() => _duration = v),
          ),
          const SizedBox(height: 20),
          Text(
            'Date',
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime.now().subtract(const Duration(days: 30)),
                lastDate: DateTime.now(),
              );
              if (picked != null) setState(() => _date = picked);
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.15),
                ),
              ),
              child: Text(
                '${_date.month}/${_date.day}/${_date.year}',
                style: GoogleFonts.nunito(fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Note (optional)',
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _noteController,
            decoration: InputDecoration(
              hintText: 'How was your session?',
              hintStyle: GoogleFonts.nunito(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await ref.read(meditationProvider.notifier).addManualEntry(
                      durationMinutes: _duration,
                      date: _date,
                      note: _noteController.text.isEmpty
                          ? null
                          : _noteController.text,
                    );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '+${_duration.toInt()} minutes added to your Peace Bank!',
                        style: GoogleFonts.nunito(fontWeight: FontWeight.w600),
                      ),
                      backgroundColor: PeaceBankTheme.sage,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                  _noteController.clear();
                  setState(() => _duration = 10);
                }
              },
              child: const Text('Log Meditation'),
            ),
          ),
        ],
      ),
    );
  }
}
