import 'package:drosophila_core/src/models/criterion.dart';
import 'package:drosophila_core/src/models/criterion_category.dart';
import 'package:drosophila_core/src/models/match_result.dart';
import 'package:drosophila_core/src/models/patient_profile.dart';
import 'package:drosophila_core/src/models/trial_model.dart';
import 'package:drosophila_core/src/engine/matchers/biomarker_matcher.dart';
import 'package:drosophila_core/src/engine/matchers/demographic_matcher.dart';
import 'package:drosophila_core/src/engine/matchers/ecog_matcher.dart';
import 'package:drosophila_core/src/engine/matchers/generic_matcher.dart';
import 'package:drosophila_core/src/engine/matchers/lab_matcher.dart';
import 'package:drosophila_core/src/engine/matchers/matcher.dart';
import 'package:drosophila_core/src/engine/matchers/staging_matcher.dart';
import 'package:drosophila_core/src/engine/matchers/therapy_matcher.dart';
import 'package:drosophila_core/src/engine/scoring.dart';

/// Evaluates all criteria for a patient-trial pair.
class MatchingEngine {
  /// Creates a [MatchingEngine] with default matchers.
  MatchingEngine()
      : _matchers = _defaultMatchers(),
        _scorer = TrialScorer();

  final Map<CriterionCategory, CriterionMatcher> _matchers;
  final TrialScorer _scorer;
  final CriterionMatcher _genericMatcher = GenericMatcher();

  static Map<CriterionCategory, CriterionMatcher> _defaultMatchers() => {
        CriterionCategory.demographics: DemographicMatcher(),
        CriterionCategory.labs: LabMatcher(),
        CriterionCategory.staging: StagingMatcher(),
        CriterionCategory.biomarkers: BiomarkerMatcher(),
        CriterionCategory.performanceStatus: EcogMatcher(),
        CriterionCategory.priorTherapy: TherapyMatcher(),
      };

  /// Match a single trial against a patient profile.
  TrialMatchResult match(TrialModel trial, PatientProfile patient) {
    final results = <CriterionMatchResult>[];

    for (final criterion in trial.allCriteria) {
      final result = _evaluateCriterion(criterion, patient);
      results.add(result);
    }

    return TrialMatchResult(
      trial: trial,
      criterionResults: results,
      score: _scorer.score(results),
      verdict: _scorer.overallVerdict(results),
    );
  }

  /// Match multiple trials and return ranked results.
  List<TrialMatchResult> matchAll(
    List<TrialModel> trials,
    PatientProfile patient,
  ) {
    final results = trials.map((trial) => match(trial, patient)).toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    return results;
  }

  CriterionMatchResult _evaluateCriterion(
    StructuredCriterion criterion,
    PatientProfile patient,
  ) {
    // Skip consent/noise criteria
    if (criterion.category == CriterionCategory.consent) {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.met,
        reason: 'Consent criterion — skipped',
      );
    }

    final matcher = _matchers[criterion.category] ?? _genericMatcher;
    return matcher.evaluate(criterion, patient);
  }
}
