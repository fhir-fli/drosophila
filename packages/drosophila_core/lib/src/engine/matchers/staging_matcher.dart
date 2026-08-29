import 'package:drosophila_core/src/engine/matchers/matcher.dart';
import 'package:drosophila_core/src/mappings/staging_mappings.dart';
import 'package:drosophila_core/src/models/criterion.dart';
import 'package:drosophila_core/src/models/match_result.dart';
import 'package:drosophila_core/src/models/patient_profile.dart';
import 'package:drosophila_core/src/models/structured_value.dart';

/// Matches cancer staging criteria against patient data.
class StagingMatcher extends CriterionMatcher {
  @override
  CriterionMatchResult evaluate(
    StructuredCriterion criterion,
    PatientProfile patient,
  ) {
    final value = criterion.structuredValue;

    if (value is! StagingRequirement) {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.indeterminate,
        reason: 'Unstructured staging criterion',
      );
    }

    if (patient.staging.isEmpty) {
      return CriterionMatchResult(
        criterion: criterion,
        verdict: MatchVerdict.indeterminate,
        reason: 'No staging data available',
      );
    }

    // Check if any patient stage matches
    for (final staging in patient.staging) {
      if (staging.stage == null) continue;

      final normalizedPatientStage = _normalizePatientStage(staging.stage!);
      if (normalizedPatientStage == null) continue;

      final met = value.acceptedStages.any(
        (accepted) => _stagesMatch(normalizedPatientStage, accepted),
      );

      final effectiveMet = criterion.isExclusion ? !met : met;

      return CriterionMatchResult(
        criterion: criterion,
        verdict: effectiveMet ? MatchVerdict.met : MatchVerdict.notMet,
        patientValue: staging.stage,
        reason: effectiveMet
            ? 'Patient stage $normalizedPatientStage matches '
                '${value.acceptedStages}'
            : 'Patient stage $normalizedPatientStage does not match '
                '${value.acceptedStages}',
      );
    }

    return CriterionMatchResult(
      criterion: criterion,
      verdict: MatchVerdict.indeterminate,
      reason: 'Could not normalize patient staging data',
    );
  }

  String? _normalizePatientStage(String stageText) {
    final lower = stageText.toLowerCase().trim();
    return stageNormalization[lower] ?? stageNormalization['stage $lower'];
  }

  bool _stagesMatch(String patientStage, String acceptedStage) {
    if (patientStage == acceptedStage) return true;

    // Check if patient's specific substage matches a general stage
    // e.g., patient "IIIA" matches accepted "III"
    final patientOrder = stageOrder[patientStage];
    final acceptedOrder = stageOrder[acceptedStage];

    if (patientOrder == null || acceptedOrder == null) return false;

    // If accepted is a general stage (no letter suffix), match any substage
    if (acceptedStage.length <= 3 &&
        !RegExp(r'[A-C]$').hasMatch(acceptedStage)) {
      return patientOrder == acceptedOrder;
    }

    return false;
  }
}
