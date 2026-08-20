import 'package:drosophila_core/drosophila_core.dart';
import 'package:flutter/material.dart';

import 'package:drosophila_flutter/src/theme/drosophila_theme.dart';

class VerdictBadge extends StatelessWidget {
  const VerdictBadge({required this.verdict, super.key});

  final MatchVerdict verdict;

  @override
  Widget build(BuildContext context) {
    final (icon, label, fg, bg) = switch (verdict) {
      MatchVerdict.met => (
          Icons.check_circle_rounded,
          'Met',
          DrosophilaColors.met,
          DrosophilaColors.metLight,
        ),
      MatchVerdict.notMet => (
          Icons.cancel_rounded,
          'Not met',
          DrosophilaColors.notMet,
          DrosophilaColors.notMetLight,
        ),
      MatchVerdict.indeterminate => (
          Icons.help_rounded,
          'Unknown',
          DrosophilaColors.indeterminate,
          DrosophilaColors.indeterminateLight,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
