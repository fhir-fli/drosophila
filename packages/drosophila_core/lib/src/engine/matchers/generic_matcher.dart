import 'package:drosophila_core/src/models/criterion.dart';
import 'package:drosophila_core/src/models/match_result.dart';
import 'package:drosophila_core/src/models/patient_profile.dart';
import 'package:drosophila_core/src/engine/matchers/matcher.dart';

/// Generic matcher for unstructured or unsupported criterion categories.
///
/// Always returns [MatchVerdict.indeterminate] — these criteria need
/// manual clinician review.
class GenericMatcher extends CriterionMatcher {
  @override
  CriterionMatchResult evaluate(
    StructuredCriterion criterion,
    PatientProfile patient,
  ) {
    return CriterionMatchResult(
      criterion: criterion,
      verdict: MatchVerdict.indeterminate,
      reason: 'Requires manual review: ${criterion.category.name}',
    );
  }
}
