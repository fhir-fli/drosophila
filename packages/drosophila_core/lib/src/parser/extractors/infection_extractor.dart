import 'package:drosophila_core/src/models/structured_value.dart';
import 'package:drosophila_core/src/parser/text_patterns.dart';
import 'package:drosophila_core/src/parser/extractors/extractor.dart';

/// Extracts infection-related requirements from criterion text.
class InfectionExtractor extends CriterionExtractor {
  @override
  StructuredValue? extract(String text) {
    final normalized = normalizeText(text);

    // Most infection criteria are exclusions (HIV, HBV, HCV positive)
    // We extract them as unstructured but categorized
    final infections = <String>[];

    if (normalized.contains('hiv') ||
        normalized.contains('human immunodeficiency')) {
      infections.add('HIV');
    }
    if (normalized.contains('hepatitis b') ||
        normalized.contains('hbv') ||
        normalized.contains('hbsag')) {
      infections.add('HBV');
    }
    if (normalized.contains('hepatitis c') || normalized.contains('hcv')) {
      infections.add('HCV');
    }
    if (normalized.contains('tuberculosis') ||
        RegExp(r'\btb\b').hasMatch(normalized)) {
      infections.add('TB');
    }

    if (infections.isEmpty) {
      return UnstructuredCriterion(normalizedText: normalized);
    }

    return UnstructuredCriterion(
      normalizedText: '${infections.join(", ")} testing required',
    );
  }
}
