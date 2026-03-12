import 'package:drosophila_core/src/models/criterion.dart';
import 'package:drosophila_core/src/models/match_result.dart';
import 'package:drosophila_core/src/models/patient_profile.dart';

/// Base class for criterion matchers.
abstract class CriterionMatcher {
  /// Evaluate a criterion against a patient profile.
  CriterionMatchResult evaluate(
    StructuredCriterion criterion,
    PatientProfile patient,
  );
}
