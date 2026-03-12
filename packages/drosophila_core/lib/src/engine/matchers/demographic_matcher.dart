import 'package:drosophila_core/src/models/criterion.dart';
import 'package:drosophila_core/src/models/match_result.dart';
import 'package:drosophila_core/src/models/patient_profile.dart';
import 'package:drosophila_core/src/models/structured_value.dart';
import 'package:drosophila_core/src/engine/matchers/matcher.dart';

/// Matches demographic criteria (age, sex) against patient data.
class DemographicMatcher extends CriterionMatcher {
  @override
  CriterionMatchResult evaluate(
    StructuredCriterion criterion,
    PatientProfile patient,
  ) {
    final value = criterion.structuredValue;

    if (value is AgeRange) {
      return _matchAge(criterion, value, patient);
    }

    return CriterionMatchResult(
      criterion: criterion,
      verdict: MatchVerdict.indeterminate,
      reason: 'Unstructured demographic criterion',
    );
  }

  CriterionMatchResult _matchAge(
    StructuredCriterion criterion,
    AgeRange range,
    PatientProfile patient,
  ) {
    if (patient.age == null) {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.indeterminate,
        reason: 'Patient age not available',
      );
    }

    final age = patient.age!;
    var met = true;

    if (range.minYears != null && age < range.minYears!) met = false;
    if (range.maxYears != null && age > range.maxYears!) met = false;

    // Invert for exclusion criteria
    if (criterion.isExclusion) met = !met;

    return CriterionMatchResult(
      criterion: criterion,
      verdict: met ? MatchVerdict.met : MatchVerdict.notMet,
      patientValue: 'Age $age',
      reason: met
          ? 'Age $age is within range ${range.toString()}'
          : 'Age $age is outside range ${range.toString()}',
    );
  }
}
