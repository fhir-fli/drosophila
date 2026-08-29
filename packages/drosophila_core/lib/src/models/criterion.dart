import 'package:drosophila_core/src/models/criterion_category.dart';
import 'package:drosophila_core/src/models/structured_value.dart';
import 'package:meta/meta.dart';

/// A raw eligibility criterion as extracted from a FHIR Group resource.
@immutable
class RawCriterion {
  const RawCriterion({
    required this.text,
    required this.isExclusion,
  });

  /// The original free text from Group.characteristic.valueCodeableConcept.text
  final String text;

  /// Whether this is an exclusion criterion, from
  /// `Group.characteristic.exclude`.
  final bool isExclusion;

  @override
  String toString() => '${isExclusion ? "EXCLUDE" : "INCLUDE"}: $text';
}

/// A parsed, structured eligibility criterion.
@immutable
class StructuredCriterion {
  const StructuredCriterion({
    required this.rawText,
    required this.category,
    required this.isExclusion,
    this.structuredValue,
    this.confidence = 0.0,
  });

  /// The original free text from Group.characteristic.
  final String rawText;

  /// The classified category of this criterion.
  final CriterionCategory category;

  /// Whether this is an exclusion criterion.
  final bool isExclusion;

  /// The parsed structured value, or null if unparseable.
  final StructuredValue? structuredValue;

  /// Confidence of the parse (0.0-1.0).
  final double confidence;

  /// Whether this criterion was successfully parsed into a structured form.
  bool get isStructured => structuredValue != null;

  @override
  String toString() =>
      '${isExclusion ? "EXCLUDE" : "INCLUDE"} [${category.name}] '
      '${structuredValue ?? rawText} '
      '(${(confidence * 100).toStringAsFixed(0)}%)';
}
