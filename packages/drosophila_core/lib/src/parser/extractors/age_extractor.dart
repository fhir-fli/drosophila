import 'package:drosophila_core/src/models/structured_value.dart';
import 'package:drosophila_core/src/parser/text_patterns.dart';
import 'package:drosophila_core/src/parser/extractors/extractor.dart';

/// Extracts age requirements from criterion text.
class AgeExtractor extends CriterionExtractor {
  @override
  StructuredValue? extract(String text) {
    final normalized = normalizeText(text);

    // Try range first: "18 to 75 years"
    final rangeMatch = ageRangePattern.firstMatch(normalized);
    if (rangeMatch != null) {
      final min = int.tryParse(rangeMatch.group(1)!);
      final max = int.tryParse(rangeMatch.group(2)!);
      if (min != null && max != null) {
        return AgeRange(minYears: min, maxYears: max);
      }
    }

    // Try single age with comparator
    int? minAge;
    int? maxAge;

    // Check for "at least N" / "no more than N" phrasing
    final atLeast = atLeastPattern.firstMatch(normalized);
    if (atLeast != null) {
      minAge = int.tryParse(atLeast.group(1)!);
    }

    final noMoreThan = noMoreThanPattern.firstMatch(normalized);
    if (noMoreThan != null) {
      maxAge = int.tryParse(noMoreThan.group(1)!);
    }

    // Check for comparator patterns: ">=18 years", "age > 18"
    for (final match in agePattern.allMatches(normalized)) {
      final comp = match.group(1);
      final value = int.tryParse(match.group(2) ?? '');
      if (value == null) continue;

      switch (comp) {
        case '>=' || '≥':
          minAge ??= value;
        case '>' :
          minAge ??= value + 1;
        case '<=' || '≤':
          maxAge ??= value;
        case '<':
          maxAge ??= value - 1;
        case null:
          // Bare age, check context
          if (normalized.contains('older') ||
              normalized.contains('minimum') ||
              normalized.contains('at least')) {
            minAge ??= value;
          } else if (normalized.contains('younger') ||
              normalized.contains('maximum') ||
              normalized.contains('up to')) {
            maxAge ??= value;
          } else {
            // Default: treat as minimum age
            minAge ??= value;
          }
      }
    }

    if (minAge != null || maxAge != null) {
      return AgeRange(minYears: minAge, maxYears: maxAge);
    }

    return null;
  }
}
