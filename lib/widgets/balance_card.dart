import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/peace_bank_provider.dart';
import '../theme.dart';

class BalanceCard extends StatelessWidget {
  final PeaceBankState bankState;

  const BalanceCard({super.key, required this.bankState});

  @override
  Widget build(BuildContext context) {
    final color = PeaceBankTheme.statusColor(bankState.balanceMinutes);
    final statusLabel = _statusLabel(bankState.status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.3),
            color.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Text(
            'Peace Bank',
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${bankState.balanceMinutes.toInt()}',
            style: GoogleFonts.nunito(
              fontSize: 64,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          Text(
            'minutes',
            style: GoogleFonts.nunito(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusLabel,
              style: GoogleFonts.nunito(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color.withValues(alpha: 1.0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(BankStatus status) {
    switch (status) {
      case BankStatus.abundant:
        return 'Abundant';
      case BankStatus.moderate:
        return 'Getting Low';
      case BankStatus.low:
        return 'Low';
      case BankStatus.empty:
        return 'Empty — Time to Meditate';
    }
  }
}
