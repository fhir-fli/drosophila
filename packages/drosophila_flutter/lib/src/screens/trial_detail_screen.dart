import 'package:drosophila_core/drosophila_core.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:drosophila_flutter/src/theme/drosophila_theme.dart';
import 'package:drosophila_flutter/src/widgets/criterion_row.dart';
import 'package:drosophila_flutter/src/widgets/score_ring.dart';
import 'package:drosophila_flutter/src/widgets/verdict_badge.dart';
import 'package:drosophila_flutter/src/widgets/verdict_counts.dart';

class TrialDetailScreen extends StatelessWidget {
  const TrialDetailScreen({required this.result, super.key});

  final TrialMatchResult result;

  TrialModel get trial => result.trial;

  @override
  Widget build(BuildContext context) {
    final inclusion = result.criterionResults
        .where((r) => !r.criterion.isExclusion)
        .toList();
    final exclusion = result.criterionResults
        .where((r) => r.criterion.isExclusion)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          trial.nctId,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // Header section
          _HeaderSection(result: result),
          const Divider(height: 1),

          // Inclusion criteria
          if (inclusion.isNotEmpty)
            _CriteriaSection(
              title: 'Inclusion Criteria',
              results: inclusion,
            ),

          // Exclusion criteria
          if (exclusion.isNotEmpty)
            _CriteriaSection(
              title: 'Exclusion Criteria',
              results: exclusion,
            ),

          // Trial info
          _TrialInfoSection(trial: trial),

          // Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openClinicalTrials(trial.nctId),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('ClinicalTrials.gov'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openClinicalTrials(String nctId) async {
    final uri = Uri.parse(
      'https://clinicaltrials.gov/study/$nctId',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({required this.result});

  final TrialMatchResult result;

  @override
  Widget build(BuildContext context) {
    final trial = result.trial;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Phase + Status row
          Row(
            children: [
              if (trial.phase != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    trial.phase!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context)
                          .colorScheme
                          .onPrimaryContainer,
                    ),
                  ),
                ),
              if (trial.status != null) ...[
                const SizedBox(width: 8),
                Text(
                  trial.status!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: DrosophilaColors.textSecondary,
                  ),
                ),
              ],
              const Spacer(),
              VerdictBadge(verdict: result.verdict),
            ],
          ),
          const SizedBox(height: 10),

          // Title
          Text(
            trial.title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              height: 1.3,
              color: DrosophilaColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),

          // Score + counts row
          Row(
            children: [
              ScoreRing(score: result.score, size: 48),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VerdictCounts(
                    met: result.metCount,
                    notMet: result.notMetCount,
                    indeterminate: result.indeterminateCount,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${result.criterionResults.length} total criteria',
                    style: const TextStyle(
                      fontSize: 12,
                      color: DrosophilaColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CriteriaSection extends StatelessWidget {
  const _CriteriaSection({
    required this.title,
    required this.results,
  });

  final String title;
  final List<CriterionMatchResult> results;

  @override
  Widget build(BuildContext context) {
    // Sort: met first, then indeterminate, then notMet
    final sorted = [...results]..sort((a, b) {
        const order = {
          MatchVerdict.met: 0,
          MatchVerdict.indeterminate: 1,
          MatchVerdict.notMet: 2,
        };
        return order[a.verdict]!.compareTo(order[b.verdict]!);
      });

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: DrosophilaColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ...sorted.map((r) => CriterionRow(result: r)),
        ],
      ),
    );
  }
}

class _TrialInfoSection extends StatelessWidget {
  const _TrialInfoSection({required this.trial});

  final TrialModel trial;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Trial Details',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: DrosophilaColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (trial.description != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                trial.description!,
                style: const TextStyle(
                  fontSize: 13,
                  color: DrosophilaColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
          if (trial.conditions.isNotEmpty)
            _InfoRow(
              label: 'Conditions',
              value: trial.conditions.join(', '),
            ),
          if (trial.interventions.isNotEmpty)
            _InfoRow(
              label: 'Interventions',
              value: trial.interventions.join(', '),
            ),
          if (trial.sponsor != null)
            _InfoRow(label: 'Sponsor', value: trial.sponsor!),
          if (trial.enrollmentCount != null)
            _InfoRow(
              label: 'Enrollment',
              value: '${trial.enrollmentCount} participants',
            ),
          if (trial.locations.isNotEmpty)
            _InfoRow(
              label: 'Sites',
              value: '${trial.locations.length} location'
                  '${trial.locations.length == 1 ? '' : 's'}',
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: DrosophilaColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: DrosophilaColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
