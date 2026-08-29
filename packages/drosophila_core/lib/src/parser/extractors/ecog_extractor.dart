import 'package:drosophila_core/src/models/structured_value.dart';
import 'package:drosophila_core/src/parser/extractors/extractor.dart';
import 'package:drosophila_core/src/parser/text_patterns.dart';

/// Extracts ECOG/Karnofsky performance status requirements.
class EcogExtractor extends CriterionExtractor {
  static final _ecogScorePattern = RegExp(
    r'ecog\s*(?:performance\s*)?(?:status\s*)?(?:score\s*)?(?:of\s*)?'
    r'(?:(<=|≤|>=|≥|<|>|=)\s*)?(\d)',
    caseSensitive: false,
  );

  static final _ecogRangePattern = RegExp(
    r'ecog\s*(?:performance\s*)?(?:status\s*)?(?:score\s*)?(?:of\s*)?'
    r'(\d)\s*(?:to|-)\s*(\d)',
    caseSensitive: false,
  );

  static final _karnofskyPattern = RegExp(
    r'karnofsky\s*(?:performance\s*)?(?:status\s*)?(?:score\s*)?(?:of\s*)?'
    r'(?:(>=|≥|<=|≤|>|<|=)\s*)?(\d{2,3})',
    caseSensitive: false,
  );

  @override
  StructuredValue? extract(String text) {
    final normalized = normalizeText(text);

    // Try ECOG range: "ECOG 0-2"
    final rangeMatch = _ecogRangePattern.firstMatch(normalized);
    if (rangeMatch != null) {
      final max = int.tryParse(rangeMatch.group(2)!);
      if (max != null) return EcogRequirement(maxScore: max);
    }

    // Try "ECOG 0 or 1" pattern (before score pattern to avoid
    // the score pattern matching just the first digit)
    final orMatch = RegExp(
      r'ecog\s*(?:performance\s*)?(?:status\s*)?'
      r'(?:score\s*)?(?:of\s*)?'
      r'(\d)\s*(?:or|,)\s*(\d)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (orMatch != null) {
      final a = int.tryParse(orMatch.group(1)!);
      final b = int.tryParse(orMatch.group(2)!);
      if (a != null && b != null) {
        return EcogRequirement(maxScore: a > b ? a : b);
      }
    }

    // Try ECOG score: "ECOG ≤2"
    final ecogMatch = _ecogScorePattern.firstMatch(normalized);
    if (ecogMatch != null) {
      final comp = ecogMatch.group(1);
      final score = int.tryParse(ecogMatch.group(2)!);
      if (score != null) {
        switch (comp) {
          case '<=' || '≤' || null:
            return EcogRequirement(maxScore: score);
          case '<':
            return EcogRequirement(maxScore: score - 1);
          case '>=' || '≥':
            return const EcogRequirement(maxScore: 4);
          case '=':
            return EcogRequirement(maxScore: score);
          default:
            return EcogRequirement(maxScore: score);
        }
      }
    }

    // Try Karnofsky: "Karnofsky >=70"
    final karnofskyMatch = _karnofskyPattern.firstMatch(normalized);
    if (karnofskyMatch != null) {
      final score = int.tryParse(karnofskyMatch.group(2)!);
      if (score != null) {
        // Convert Karnofsky to ECOG
        int ecog;
        if (score >= 90) {
          ecog = 0;
        } else if (score >= 70) {
          ecog = 1;
        } else if (score >= 50) {
          ecog = 2;
        } else if (score >= 30) {
          ecog = 3;
        } else {
          ecog = 4;
        }
        return EcogRequirement(maxScore: ecog);
      }
    }

    return null;
  }
}
