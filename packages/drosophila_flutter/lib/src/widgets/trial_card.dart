import 'package:drosophila_core/drosophila_core.dart';
import 'package:flutter/material.dart';

import 'package:drosophila_flutter/src/theme/drosophila_theme.dart';
import 'package:drosophila_flutter/src/widgets/score_ring.dart';
import 'package:drosophila_flutter/src/widgets/verdict_counts.dart';

class TrialCard extends StatelessWidget {
  const TrialCard({
    required this.result,
    required this.onTap,
    super.key,
  });

  final TrialMatchResult result;
  final VoidCallback onTap;

  List<String> get _keyReasons {
    final reasons = <String>[];
    for (final cr in result.criterionResults) {
      if (cr.verdict == MatchVerdict.met && cr.patientValue != null) {
        final cat = cr.criterion.category;
        final label = switch (cat) {
          CriterionCategory.biomarkers =>
            cr.patientValue!,
          CriterionCategory.staging =>
            cr.patientValue!,
          CriterionCategory.performanceStatus =>
            'ECOG ${cr.patientValue}',
          _ => null,
        };
        if (label != null && !reasons.contains(label)) {
          reasons.add(label);
        }
      }
      if (reasons.length >= 3) break;
    }
    return reasons;
  }

  @override
  Widget build(BuildContext context) {
    final trial = result.trial;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScoreRing(score: result.score),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // NCT ID + Phase
                    Row(
                      children: [
                        Text(
                          trial.nctId,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color:
                                Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        if (trial.phase != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              trial.phase!,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                        if (trial.status != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            trial.status!,
                            style: const TextStyle(
                              fontSize: 11,
                              color: DrosophilaColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Title
                    Text(
                      trial.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                        color: DrosophilaColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Key reasons as chips
                    if (_keyReasons.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: _keyReasons
                              .map(
                                (r) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: DrosophilaColors.metLight,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    r,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: DrosophilaColors.met,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),

                    // Verdict counts
                    VerdictCounts(
                      met: result.metCount,
                      notMet: result.notMetCount,
                      indeterminate: result.indeterminateCount,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: DrosophilaColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
