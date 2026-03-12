import 'package:drosophila_core/src/mappings/loinc_mappings.dart';
import 'package:drosophila_core/src/models/structured_value.dart';
import 'package:drosophila_core/src/parser/text_patterns.dart';
import 'package:drosophila_core/src/parser/extractors/extractor.dart';

/// Extracts laboratory value requirements from criterion text.
class LabExtractor extends CriterionExtractor {
  @override
  StructuredValue? extract(String text) {
    final normalized = normalizeText(text);

    // Find which lab is being referenced
    LoincMapping? labMapping;
    String? matchedName;
    for (final entry in labLoincMappings.entries) {
      if (normalized.contains(entry.key)) {
        // Prefer longer matches
        if (matchedName == null || entry.key.length > matchedName.length) {
          labMapping = entry.value;
          matchedName = entry.key;
        }
      }
    }

    if (labMapping == null) return null;

    // Try ULN/LLN pattern: "AST ≤2.5 x ULN"
    final ulnMatch = ulnPattern.firstMatch(normalized);
    if (ulnMatch != null) {
      final comp = ulnMatch.group(1);
      final multiplier = double.tryParse(ulnMatch.group(2)!);
      if (multiplier != null) {
        return LabRequirement(
          loincCode: labMapping.code,
          displayName: labMapping.display,
          comparator: _parseComparator(comp) ?? Comparator.lessOrEqual,
          value: multiplier,
          unit: 'x ULN',
        );
      }
    }

    // Try comparator + value pattern: "ANC >=1500/uL"
    final cvMatch = comparatorValuePattern.firstMatch(
      normalized.substring(normalized.indexOf(matchedName!)),
    );
    if (cvMatch != null) {
      final comp = _parseComparator(cvMatch.group(1));
      final value = double.tryParse(cvMatch.group(2)!);
      if (comp != null && value != null) {
        return LabRequirement(
          loincCode: labMapping.code,
          displayName: labMapping.display,
          comparator: comp,
          value: value,
          unit: _extractUnit(normalized) ?? labMapping.unit,
        );
      }
    }

    // Try "at least N" or "no more than N" style
    final atLeast = atLeastPattern.firstMatch(normalized);
    if (atLeast != null) {
      final value = double.tryParse(atLeast.group(1)!);
      if (value != null) {
        return LabRequirement(
          loincCode: labMapping.code,
          displayName: labMapping.display,
          comparator: Comparator.greaterOrEqual,
          value: value,
          unit: _extractUnit(normalized) ?? labMapping.unit,
        );
      }
    }

    final noMoreThan = noMoreThanPattern.firstMatch(normalized);
    if (noMoreThan != null) {
      final value = double.tryParse(noMoreThan.group(1)!);
      if (value != null) {
        return LabRequirement(
          loincCode: labMapping.code,
          displayName: labMapping.display,
          comparator: Comparator.lessOrEqual,
          value: value,
          unit: _extractUnit(normalized) ?? labMapping.unit,
        );
      }
    }

    return null;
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
      case '=':
        return Comparator.equalTo;
      default:
        return null;
    }
  }

  String? _extractUnit(String text) {
    final match = unitPattern.firstMatch(text);
    return match?.group(0);
  }
}
