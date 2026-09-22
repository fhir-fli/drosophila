import 'package:drosophila_core/src/models/structured_value.dart';
import 'package:drosophila_core/src/parser/extractors/extractor.dart';
import 'package:drosophila_core/src/parser/text_patterns.dart';

/// Extracts cardiac function requirements from criterion text.
class CardiacExtractor extends CriterionExtractor {
  static final _lvefPattern = RegExp(
    r'(?:lvef|left\s+ventricular\s+ejection\s+fraction|ejection\s+fraction)'
    r'\s*(?:of\s*)?(?:(>=|<=|>|<|≥|≤)\s*)?(\d+)\s*%?',
    caseSensitive: false,
  );

  static final _qtcPattern = RegExp(
    r'(?:qtc|qtcf|corrected\s+qt(?:\s+interval)?)'
    r'\s*(?:of\s*)?(?:(>=|<=|>|<|≥|≤)\s*)?(\d+)\s*(?:ms(?:ec)?)?',
    caseSensitive: false,
  );

  @override
  StructuredValue? extract(String text) {
    final normalized = normalizeText(text);
    final labs = <LabRequirement>[];

    // LVEF
    final lvefMatch = _lvefPattern.firstMatch(normalized);
    if (lvefMatch != null) {
      final comp =
          _parseComparator(lvefMatch.group(1)) ?? Comparator.greaterOrEqual;
      final value = double.tryParse(lvefMatch.group(2)!);
      if (value != null) {
        labs.add(
          LabRequirement(
            loincCode: '10230-1',
            displayName: 'LVEF',
            comparator: comp,
            value: value,
            unit: '%',
          ),
        );
      }
    }

    // QTc
    final qtcMatch = _qtcPattern.firstMatch(normalized);
    if (qtcMatch != null) {
      final comp =
          _parseComparator(qtcMatch.group(1)) ?? Comparator.lessOrEqual;
      final value = double.tryParse(qtcMatch.group(2)!);
      if (value != null) {
        labs.add(
          LabRequirement(
            loincCode: '8636-3',
            displayName: 'QTc',
            comparator: comp,
            value: value,
            unit: 'ms',
          ),
        );
      }
    }

    if (labs.isEmpty) {
      return const OrganFunctionRequirement(organ: 'cardiac');
    }

    return OrganFunctionRequirement(organ: 'cardiac', specificLabs: labs);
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
