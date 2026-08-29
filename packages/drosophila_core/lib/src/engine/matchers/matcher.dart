import 'package:drosophila_core/src/models/criterion.dart';
import 'package:drosophila_core/src/models/match_result.dart';
import 'package:drosophila_core/src/models/patient_profile.dart';

/// Base class for criterion matchers.
// A strategy interface with several implementations selected at runtime,
// not a single function: the lint cannot see the subclasses.
// ignore: one_member_abstracts
abstract class CriterionMatcher {
  /// Evaluate a criterion against a patient profile.
  CriterionMatchResult evaluate(
    StructuredCriterion criterion,
    PatientProfile patient,
  );
}
