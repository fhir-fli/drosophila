import 'package:drosophila_core/src/models/criterion.dart';
import 'package:drosophila_core/src/models/match_result.dart';
import 'package:drosophila_core/src/models/patient_profile.dart';
import 'package:drosophila_core/src/models/structured_value.dart';
import 'package:drosophila_core/src/engine/matchers/matcher.dart';

/// Matches ECOG/Karnofsky performance status criteria against patient data.
class EcogMatcher extends CriterionMatcher {
  @override
  CriterionMatchResult evaluate(
    StructuredCriterion criterion,
    PatientProfile patient,
  ) {
    final value = criterion.structuredValue;

    if (value is! EcogRequirement) {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.indeterminate,
        reason: 'Unstructured performance status criterion',
      );
    }

    if (patient.performanceStatus == null) {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.indeterminate,
        reason: 'No performance status data available',
      );
    }

    final ecogScore = patient.performanceStatus!.ecogEquivalent;
    final met = ecogScore <= value.maxScore;
    final effectiveMet = criterion.isExclusion ? !met : met;

    return CriterionMatchResult(
      criterion: criterion,
      verdict: effectiveMet ? MatchVerdict.met : MatchVerdict.notMet,
      patientValue: 'ECOG $ecogScore',
      reason: 'ECOG $ecogScore ${met ? "≤" : ">"} ${value.maxScore}',
    );
  }
}
