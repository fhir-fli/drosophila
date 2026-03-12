import 'package:meta/meta.dart';

import 'package:drosophila_core/src/models/criterion.dart';
import 'package:drosophila_core/src/models/trial_model.dart';

/// Verdict for a criterion or overall trial match.
enum MatchVerdict {
  /// The criterion is met by the patient data.
  met,

  /// The criterion is not met by the patient data.
  notMet,

  /// Cannot determine — insufficient patient data or unparsed criterion.
  indeterminate,
}

/// Result of matching a single criterion against a patient.
@immutable
class CriterionMatchResult {
  const CriterionMatchResult({
    required this.criterion,
    required this.verdict,
    this.patientValue,
    this.reason,
  });

  final StructuredCriterion criterion;
  final MatchVerdict verdict;

  /// The patient's actual value for comparison (display string).
  final String? patientValue;

  /// Human-readable explanation of the match result.
  final String? reason;

  @override
  String toString() =>
      '${verdict.name}: ${criterion.rawText}'
      '${patientValue != null ? ' (patient: $patientValue)' : ''}'
      '${reason != null ? ' — $reason' : ''}';
}

/// Result of matching a full trial against a patient.
@immutable
class TrialMatchResult {
  const TrialMatchResult({
    required this.trial,
    required this.criterionResults,
    required this.score,
    required this.verdict,
  });

  final TrialModel trial;
  final List<CriterionMatchResult> criterionResults;

  /// Overall match score (0.0-1.0).
  final double score;

  /// Overall verdict.
  final MatchVerdict verdict;

  /// Count of criteria with each verdict.
  int get metCount =>
      criterionResults.where((r) => r.verdict == MatchVerdict.met).length;

  int get notMetCount =>
      criterionResults.where((r) => r.verdict == MatchVerdict.notMet).length;

  int get indeterminateCount =>
      criterionResults
          .where((r) => r.verdict == MatchVerdict.indeterminate)
          .length;

  @override
  String toString() =>
      '${trial.title}: ${verdict.name} (score: ${score.toStringAsFixed(2)}) '
      '[met: $metCount, notMet: $notMetCount, indeterminate: $indeterminateCount]';
}
