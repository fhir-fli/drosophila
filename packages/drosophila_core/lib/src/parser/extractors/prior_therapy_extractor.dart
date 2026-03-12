import 'package:drosophila_core/src/models/structured_value.dart';
import 'package:drosophila_core/src/parser/text_patterns.dart';
import 'package:drosophila_core/src/parser/extractors/extractor.dart';

/// Extracts prior therapy requirements from criterion text.
class PriorTherapyExtractor extends CriterionExtractor {
  static final _lineCountPattern = RegExp(
    r'(?:(?:at\s+least|>=|≥|minimum)\s+)?(\d+)\s*(?:or\s+more\s+)?'
    r'(?:prior\s+)?lines?\s+of\s+(?:systemic\s+)?(?:therapy|treatment)',
    caseSensitive: false,
  );

  static final _ordinalLinePattern = RegExp(
    r'(first|second|third|fourth|1st|2nd|3rd|4th)\s*[-\s]?\s*line',
    caseSensitive: false,
  );

  static final _therapyNamePattern = RegExp(
    r'\b(chemotherapy|immunotherapy|radiation(?:\s+therapy)?|'
    r'endocrine\s+therapy|hormonal?\s+therapy|targeted\s+therapy|'
    r'anti-?pd-?[l1]|checkpoint\s+inhibitor|'
    r'platinum(?:-based)?|anthracycline|taxane|'
    r'fluoropyrimidine|capecitabine|docetaxel|paclitaxel|'
    r'carboplatin|cisplatin|gemcitabine|pembrolizumab|'
    r'nivolumab|atezolizumab|trastuzumab|bevacizumab)\b',
    caseSensitive: false,
  );

  static final _timingPattern = RegExp(
    r'\b(within\s+\d+\s+(?:days?|weeks?|months?)|'
    r'(?:at\s+least|>=|≥)\s+\d+\s+(?:days?|weeks?|months?)\s+'
    r'(?:since|after|from|before)|'
    r'prior(?:\s+to)?|previous(?:ly)?|'
    r'(?:\d+)\s+(?:half-?lives?))\b',
    caseSensitive: false,
  );

  @override
  StructuredValue? extract(String text) {
    final normalized = normalizeText(text);

    // Extract line count
    int? lineCount;
    final lineMatch = _lineCountPattern.firstMatch(normalized);
    if (lineMatch != null) {
      lineCount = int.tryParse(lineMatch.group(1)!);
    }
    if (lineCount == null) {
      final ordinalMatch = _ordinalLinePattern.firstMatch(normalized);
      if (ordinalMatch != null) {
        final ordinal = ordinalMatch.group(1)!.toLowerCase();
        lineCount = _ordinalToInt(ordinal);
      }
    }

    // Extract therapy names
    final therapyNames = <String>[];
    for (final match in _therapyNamePattern.allMatches(normalized)) {
      final name = match.group(1)!;
      if (!therapyNames.contains(name.toLowerCase())) {
        therapyNames.add(name.toLowerCase());
      }
    }

    // Extract timing
    final timingMatch = _timingPattern.firstMatch(normalized);
    final timing = timingMatch?.group(0);

    if (lineCount == null && therapyNames.isEmpty && timing == null) {
      return null;
    }

    return TherapyRequirement(
      therapyNames: therapyNames,
      timing: timing,
      lineCount: lineCount,
    );
  }

  static int? _ordinalToInt(String ordinal) {
    switch (ordinal) {
      case 'first' || '1st':
        return 1;
      case 'second' || '2nd':
        return 2;
      case 'third' || '3rd':
        return 3;
      case 'fourth' || '4th':
        return 4;
      default:
        return null;
    }
  }
}
