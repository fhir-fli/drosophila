import 'package:drosophila_core/src/engine/matchers/matcher.dart';
import 'package:drosophila_core/src/models/criterion.dart';
import 'package:drosophila_core/src/models/match_result.dart';
import 'package:drosophila_core/src/models/patient_profile.dart';
import 'package:drosophila_core/src/models/structured_value.dart';

/// Matches biomarker criteria against patient data.
class BiomarkerMatcher extends CriterionMatcher {
  @override
  CriterionMatchResult evaluate(
    StructuredCriterion criterion,
    PatientProfile patient,
  ) {
    final value = criterion.structuredValue;

    if (value is! BiomarkerRequirement) {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.indeterminate,
        reason: 'Unstructured biomarker criterion',
      );
    }

    if (patient.biomarkers.isEmpty) {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.indeterminate,
        reason: 'No biomarker data available',
      );
    }

    // Find matching biomarker by name
    final matches = patient.biomarkers.where(
      (b) =>
          b.name.toLowerCase().contains(value.biomarkerName.toLowerCase()) ||
          value.biomarkerName.toLowerCase().contains(b.name.toLowerCase()),
    );

    if (matches.isEmpty) {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.indeterminate,
        reason: 'No ${value.biomarkerName} result available',
      );
    }

    final biomarker = matches.first;
    bool? met;

    // Match by status
    if (value.status != null && biomarker.status != null) {
      met = _statusMatches(biomarker.status!, value.status!);
    }

    // Match by threshold
    if (value.threshold != null &&
        value.comparator != null &&
        biomarker.value != null) {
      met = _compare(biomarker.value!, value.comparator!, value.threshold!);
    }

    if (met == null) {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.indeterminate,
        patientValue: biomarker.toString(),
        reason: 'Cannot compare ${value.biomarkerName} values',
      );
    }

    final effectiveMet = criterion.isExclusion ? !met : met;

    return CriterionMatchResult(
      criterion: criterion,
      verdict: effectiveMet ? MatchVerdict.met : MatchVerdict.notMet,
      patientValue: biomarker.toString(),
      reason: '${value.biomarkerName}: ${biomarker.status ?? biomarker.value}',
    );
  }

  bool _statusMatches(String patientStatus, String requiredStatus) {
    final p = patientStatus.toLowerCase();
    final r = requiredStatus.toLowerCase();

    if (p == r) return true;

    // Handle synonyms
    const positiveTerms = {'positive', 'amplified', 'overexpressed', 'high'};
    const negativeTerms = {
      'negative',
      'non-amplified',
      'wild-type',
      'wildtype',
      'low',
    };

    if (positiveTerms.contains(r)) return positiveTerms.contains(p);
    if (negativeTerms.contains(r)) return negativeTerms.contains(p);

    return false;
  }

  bool _compare(double actual, Comparator comparator, double target) {
    return switch (comparator) {
      Comparator.greaterThan => actual > target,
      Comparator.greaterOrEqual => actual >= target,
      Comparator.lessThan => actual < target,
      Comparator.lessOrEqual => actual <= target,
      Comparator.equalTo => actual == target,
    };
  }
}
