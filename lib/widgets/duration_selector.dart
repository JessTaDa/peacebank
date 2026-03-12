import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme.dart';

class DurationSelector extends StatelessWidget {
  final List<int> durations;
  final int selected;
  final ValueChanged<int> onSelected;

  const DurationSelector({
    super.key,
    this.durations = const [5, 10, 15, 20, 30],
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: durations.map((d) {
        final isSelected = d == selected;
        return GestureDetector(
          onTap: () => onSelected(d),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? PeaceBankTheme.sage
                  : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? PeaceBankTheme.sage
                    : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.15),
              ),
            ),
            child: Text(
              '$d min',
              style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? PeaceBankTheme.charcoal
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
