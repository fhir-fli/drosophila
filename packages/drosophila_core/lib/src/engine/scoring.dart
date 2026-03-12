import 'package:drosophila_core/src/models/match_result.dart';

/// Scores and ranks trial matches.
class TrialScorer {
  /// Score a trial match based on criterion results.
  ///
  /// Returns a score from 0.0 to 1.0 where:
  /// - 1.0 = all criteria met
  /// - 0.0 = has exclusion criteria that are not met (patient IS excluded)
  double score(List<CriterionMatchResult> results) {
    if (results.isEmpty) return 0;

    var metCount = 0;
    var indeterminateCount = 0;
    var hasExclusionFailure = false;

    for (final result in results) {
      switch (result.verdict) {
        case MatchVerdict.met:
          metCount++;
        case MatchVerdict.notMet:
          // An exclusion criterion with notMet means the patient
          // IS excluded by that criterion
          if (result.criterion.isExclusion) {
            hasExclusionFailure = true;
          }
        case MatchVerdict.indeterminate:
          indeterminateCount++;
      }
    }

    // If any exclusion criterion failed, heavily penalize
    if (hasExclusionFailure) return 0;

    // Score: met criteria weighted more than indeterminate
    final total = results.length;
    final score = (metCount + indeterminateCount * 0.3) / total;

    return score.clamp(0.0, 1.0);
  }

  /// Determine overall verdict from criterion results.
  MatchVerdict overallVerdict(List<CriterionMatchResult> results) {
    if (results.isEmpty) return MatchVerdict.indeterminate;

    final hasNotMet = results.any((r) => r.verdict == MatchVerdict.notMet);
    final hasIndeterminate =
        results.any((r) => r.verdict == MatchVerdict.indeterminate);

    // Any exclusion criterion not met = overall not met
    final hasExclusionFailure = results.any(
      (r) => r.verdict == MatchVerdict.notMet && r.criterion.isExclusion,
    );
    if (hasExclusionFailure) return MatchVerdict.notMet;

    // Any inclusion criterion not met = overall not met
    final hasInclusionFailure = results.any(
      (r) => r.verdict == MatchVerdict.notMet && !r.criterion.isExclusion,
    );
    if (hasInclusionFailure) return MatchVerdict.notMet;

    if (hasNotMet) return MatchVerdict.notMet;
    if (hasIndeterminate) return MatchVerdict.indeterminate;

    return MatchVerdict.met;
  }
}
