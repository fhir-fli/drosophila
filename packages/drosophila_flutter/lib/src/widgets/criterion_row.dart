import 'package:drosophila_core/drosophila_core.dart';
import 'package:flutter/material.dart';

import 'package:drosophila_flutter/src/theme/drosophila_theme.dart';

class CriterionRow extends StatelessWidget {
  const CriterionRow({required this.result, super.key});

  final CriterionMatchResult result;

  @override
  Widget build(BuildContext context) {
    final (icon, iconColor) = switch (result.verdict) {
      MatchVerdict.met => (
          Icons.check_circle_rounded,
          DrosophilaColors.met,
        ),
      MatchVerdict.notMet => (
          Icons.cancel_rounded,
          DrosophilaColors.notMet,
        ),
      MatchVerdict.indeterminate => (
          Icons.help_rounded,
          DrosophilaColors.indeterminate,
        ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result.criterion.rawText,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: DrosophilaColors.textPrimary,
                  ),
                ),
                if (result.patientValue != null || result.reason != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      [
                        if (result.patientValue != null)
                          'Patient: ${result.patientValue}',
                        if (result.reason != null) result.reason,
                      ].join(' — '),
                      style: const TextStyle(
                        fontSize: 12,
                        color: DrosophilaColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
