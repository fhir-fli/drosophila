import 'package:drosophila_core/src/mappings/biomarker_mappings.dart';
import 'package:drosophila_core/src/models/structured_value.dart';
import 'package:drosophila_core/src/parser/text_patterns.dart';
import 'package:drosophila_core/src/parser/extractors/extractor.dart';

/// Extracts biomarker requirements from criterion text.
class BiomarkerExtractor extends CriterionExtractor {
  static final _statusPattern = RegExp(
    r'\b(positive|negative|amplified|non-?amplified|overexpress\w*|'
    r'wild[- ]?type|mutant|mutated|deficient|proficient|'
    r'high|low|intermediate|stable|unstable)\b',
    caseSensitive: false,
  );

  static final _percentPattern = RegExp(
    r'(>=|<=|>|<|≥|≤)?\s*(\d+(?:\.\d+)?)\s*%',
  );

  @override
  StructuredValue? extract(String text) {
    final normalized = normalizeText(text);

    // Handle triple-negative
    if (RegExp(r'triple[- ]?negative', caseSensitive: false)
        .hasMatch(normalized)) {
      return const BiomarkerRequirement(
        biomarkerName: 'Triple Negative',
        status: 'negative',
      );
    }

    // Handle hormone receptor positive/negative
    final hrMatch = RegExp(
      r'hormone\s+receptor[- ]?(positive|negative)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (hrMatch != null) {
      return BiomarkerRequirement(
        biomarkerName: 'Hormone Receptor',
        status: hrMatch.group(1)!.toLowerCase(),
      );
    }

    // Find which biomarker is referenced
    BiomarkerMapping? mapping;
    String? matchedName;
    for (final entry in biomarkerMappings.entries) {
      if (normalized.contains(entry.key)) {
        if (matchedName == null || entry.key.length > matchedName.length) {
          mapping = entry.value;
          matchedName = entry.key;
        }
      }
    }

    if (mapping == null) return null;

    // Extract status
    final statusMatch = _statusPattern.firstMatch(normalized);
    final status = statusMatch?.group(1)?.toLowerCase();

    // Extract threshold percentage
    final percentMatch = _percentPattern.firstMatch(normalized);
    Comparator? comp;
    double? threshold;
    if (percentMatch != null) {
      final compStr = percentMatch.group(1);
      threshold = double.tryParse(percentMatch.group(2)!);
      comp = _parseComparator(compStr);
    }

    return BiomarkerRequirement(
      biomarkerName: mapping.display,
      status: status,
      threshold: threshold,
      comparator: comp,
    );
  }

  static Comparator? _parseComparator(String? text) {
    if (text == null) return null;
    switch (text) {
      case '>=' || '≥':
        return Comparator.greaterOrEqual;
      case '<=' || '≤':
        return Comparator.lessOrEqual;
      case '>':
        return Comparator.greaterThan;
      case '<':
        return Comparator.lessThan;
      default:
        return null;
    }
  }
}
