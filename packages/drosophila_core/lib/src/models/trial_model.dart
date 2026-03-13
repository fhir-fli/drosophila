import 'package:meta/meta.dart';

import 'package:drosophila_core/src/models/criterion.dart';

/// A parsed clinical trial with structured eligibility criteria.
@immutable
class TrialModel {
  const TrialModel({
    required this.nctId,
    required this.title,
    this.status,
    this.phase,
    this.description,
    this.conditions = const [],
    this.interventions = const [],
    this.sponsor,
    this.enrollmentCount,
    this.locations = const [],
    this.inclusionCriteria = const [],
    this.exclusionCriteria = const [],
    this.lastUpdated,
  });

  /// NCT number (e.g., "NCT12345678").
  final String nctId;

  /// Official study title.
  final String title;

  /// Overall recruitment status.
  final String? status;

  /// Study phase (e.g., "Phase 2", "Phase 3").
  final String? phase;

  /// Brief summary of the study.
  final String? description;

  /// Target conditions (e.g., ["Breast Cancer"]).
  final List<String> conditions;

  /// Intervention names.
  final List<String> interventions;

  /// Lead sponsor name.
  final String? sponsor;

  /// Target or actual enrollment count.
  final int? enrollmentCount;

  /// Study locations.
  final List<TrialLocation> locations;

  /// Parsed inclusion criteria.
  final List<StructuredCriterion> inclusionCriteria;

  /// Parsed exclusion criteria.
  final List<StructuredCriterion> exclusionCriteria;

  /// When this trial data was last updated.
  final DateTime? lastUpdated;

  /// All criteria (inclusion + exclusion).
  List<StructuredCriterion> get allCriteria => [
        ...inclusionCriteria,
        ...exclusionCriteria,
      ];

  @override
  String toString() => '$nctId: $title ($status)';
}

/// A study location.
@immutable
class TrialLocation {
  const TrialLocation({
    this.facility,
    this.city,
    this.state,
    this.country,
  });

  final String? facility;
  final String? city;
  final String? state;
  final String? country;

  @override
  String toString() =>
      [facility, city, state, country].whereType<String>().join(', ');
}
