import 'package:drosophila_core/src/engine/matchers/matcher.dart';
import 'package:drosophila_core/src/models/criterion.dart';
import 'package:drosophila_core/src/models/match_result.dart';
import 'package:drosophila_core/src/models/patient_profile.dart';
import 'package:drosophila_core/src/models/structured_value.dart';

/// Matches laboratory value criteria against patient data.
class LabMatcher extends CriterionMatcher {
  @override
  CriterionMatchResult evaluate(
    StructuredCriterion criterion,
    PatientProfile patient,
  ) {
    final value = criterion.structuredValue;

    if (value is! LabRequirement) {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.indeterminate,
        reason: 'Unstructured lab criterion',
      );
    }

    // Find matching lab result by LOINC code
    final labResults = patient.labResults
        .where((lab) => lab.loincCode == value.loincCode)
        .toList();

    if (labResults.isEmpty) {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.indeterminate,
        reason: 'No ${value.displayName} result available',
      );
    }

    // Use most recent result
    final lab = labResults.last;
    if (lab.value == null) {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.indeterminate,
        patientValue: lab.toString(),
        reason: '${value.displayName} value is null',
      );
    }

    // ULN comparisons can't be resolved without knowing the reference range
    if (value.unit == 'x ULN' || value.unit == 'x LLN') {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.indeterminate,
        patientValue: lab.toString(),
        reason: 'Cannot evaluate ULN/LLN without reference ranges',
      );
    }

    final met = _compare(lab.value!, value.comparator, value.value);
    final effectiveMet = criterion.isExclusion ? !met : met;

    return CriterionMatchResult(
      criterion: criterion,
      verdict: effectiveMet ? MatchVerdict.met : MatchVerdict.notMet,
      patientValue: lab.toString(),
      reason:
          '${value.displayName}: ${lab.value} '
          '${value.comparator.symbol} ${value.value}',
    );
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
