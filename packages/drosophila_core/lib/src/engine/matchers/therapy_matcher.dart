import 'package:drosophila_core/src/models/criterion.dart';
import 'package:drosophila_core/src/models/match_result.dart';
import 'package:drosophila_core/src/models/patient_profile.dart';
import 'package:drosophila_core/src/models/structured_value.dart';
import 'package:drosophila_core/src/engine/matchers/matcher.dart';

/// Matches prior therapy criteria against patient data.
class TherapyMatcher extends CriterionMatcher {
  @override
  CriterionMatchResult evaluate(
    StructuredCriterion criterion,
    PatientProfile patient,
  ) {
    final value = criterion.structuredValue;

    if (value is! TherapyRequirement) {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.indeterminate,
        reason: 'Unstructured therapy criterion',
      );
    }

    // Check if specific therapies are mentioned
    if (value.therapyNames.isNotEmpty) {
      final patientMeds = patient.medications
          .map((m) => m.name.toLowerCase())
          .toList();
      final patientProcs = patient.procedures
          .map((p) => p.name.toLowerCase())
          .toList();
      final allPatientTherapies = [...patientMeds, ...patientProcs];

      for (final therapy in value.therapyNames) {
        final found = allPatientTherapies.any(
          (pt) => pt.contains(therapy) || therapy.contains(pt),
        );

        if (found && criterion.isExclusion) {
          return CriterionMatchResult(
            criterion: criterion,
            verdict: MatchVerdict.notMet,
            patientValue: 'Has received $therapy',
            reason: 'Patient has received excluded therapy: $therapy',
          );
        }
        if (!found && !criterion.isExclusion) {
          // Required therapy not found — but could be data gap
          return CriterionMatchResult(
            criterion: criterion,
            verdict: MatchVerdict.indeterminate,
            reason: 'Cannot confirm patient received $therapy',
          );
        }
      }

      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.met,
        reason: 'Therapy requirements appear to be met',
      );
    }

    // Line count matching
    if (value.lineCount != null && patient.priorLinesOfTherapy != null) {
      final required = value.lineCount!;
      final actual = patient.priorLinesOfTherapy!;

      if (criterion.isExclusion) {
        // e.g., "No more than 2 prior lines" — patient has too many
        if (actual >= required) {
          return CriterionMatchResult(
            criterion: criterion,
            verdict: MatchVerdict.notMet,
            patientValue: '$actual prior lines',
            reason: 'Patient has $actual prior lines '
                '(exclusion threshold: $required)',
          );
        }
        return CriterionMatchResult(
          criterion: criterion,
          verdict: MatchVerdict.met,
          patientValue: '$actual prior lines',
          reason: 'Patient has $actual prior lines '
              '(below exclusion threshold of $required)',
        );
      }

      // Inclusion: e.g., "≥2 prior lines of therapy"
      if (actual >= required) {
        return CriterionMatchResult(
          criterion: criterion,
          verdict: MatchVerdict.met,
          patientValue: '$actual prior lines',
          reason: 'Patient has $actual prior lines (≥$required required)',
        );
      }
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.notMet,
        patientValue: '$actual prior lines',
        reason: 'Patient has $actual prior lines '
            '(requires ≥$required)',
      );
    }

    return CriterionMatchResult(
      criterion: criterion,
      verdict: MatchVerdict.indeterminate,
      reason: 'Cannot determine line count from available data',
    );
  }
}
