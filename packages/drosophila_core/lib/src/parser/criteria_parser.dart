import 'package:drosophila_core/src/models/criterion.dart';
import 'package:drosophila_core/src/models/criterion_category.dart';
import 'package:drosophila_core/src/models/structured_value.dart';
import 'package:drosophila_core/src/parser/classifier.dart';
import 'package:drosophila_core/src/parser/extractors/age_extractor.dart';
import 'package:drosophila_core/src/parser/extractors/biomarker_extractor.dart';
import 'package:drosophila_core/src/parser/extractors/cardiac_extractor.dart';
import 'package:drosophila_core/src/parser/extractors/ecog_extractor.dart';
import 'package:drosophila_core/src/parser/extractors/extractor.dart';
import 'package:drosophila_core/src/parser/extractors/infection_extractor.dart';
import 'package:drosophila_core/src/parser/extractors/lab_extractor.dart';
import 'package:drosophila_core/src/parser/extractors/prior_therapy_extractor.dart';
import 'package:drosophila_core/src/parser/extractors/staging_extractor.dart';

/// Parses raw eligibility criteria into structured forms.
///
/// Orchestrates the classify → extract pipeline.
class CriteriaParser {
  /// Creates a [CriteriaParser] with default extractors.
  CriteriaParser() : _extractors = _defaultExtractors();

  final Map<CriterionCategory, CriterionExtractor> _extractors;

  static Map<CriterionCategory, CriterionExtractor> _defaultExtractors() => {
        CriterionCategory.demographics: AgeExtractor(),
        CriterionCategory.labs: LabExtractor(),
        CriterionCategory.performanceStatus: EcogExtractor(),
        CriterionCategory.staging: StagingExtractor(),
        CriterionCategory.biomarkers: BiomarkerExtractor(),
        CriterionCategory.priorTherapy: PriorTherapyExtractor(),
        CriterionCategory.cardiac: CardiacExtractor(),
        CriterionCategory.infection: InfectionExtractor(),
      };

  /// Parse a single raw criterion into a structured criterion.
  StructuredCriterion parseCriterion(RawCriterion raw) {
    final category = CriterionClassifier.classify(raw.text);
    final extractor = _extractors[category];

    StructuredValue? value;
    var confidence = 0.0;

    if (extractor != null) {
      value = extractor.extract(raw.text);
      if (value != null) {
        confidence = _confidenceForValue(value);
      } else {
        // Classified but extraction failed
        confidence = 0.3;
      }
    } else if (category == CriterionCategory.consent) {
      // Consent criteria are skip/noise — mark with moderate confidence
      confidence = 0.8;
      value =
          UnstructuredCriterion(normalizedText: raw.text.toLowerCase().trim());
    } else {
      confidence = 0.1;
    }

    return StructuredCriterion(
      rawText: raw.text,
      category: category,
      isExclusion: raw.isExclusion,
      structuredValue: value,
      confidence: confidence,
    );
  }

  /// Parse a list of raw criteria.
  List<StructuredCriterion> parseAll(List<RawCriterion> criteria) =>
      criteria.map(parseCriterion).toList();

  /// Assign confidence based on the type and completeness of the extracted
  /// value.
  double _confidenceForValue(StructuredValue value) {
    return switch (value) {
      AgeRange() => 0.95,
      LabRequirement() => 0.9,
      EcogRequirement() => 0.95,
      StagingRequirement() => 0.85,
      BiomarkerRequirement(status: final s) => s != null ? 0.85 : 0.7,
      TherapyRequirement() => 0.75,
      DiagnosisRequirement() => 0.8,
      OrganFunctionRequirement(specificLabs: final labs) =>
        labs.isNotEmpty ? 0.85 : 0.5,
      UnstructuredCriterion() => 0.3,
    };
  }
}
