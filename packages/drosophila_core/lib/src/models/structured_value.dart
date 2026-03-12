import 'package:meta/meta.dart';

/// Sealed class representing a parsed, structured eligibility criterion value.
sealed class StructuredValue {
  const StructuredValue();
}

/// Age range requirement (e.g., "≥18 years", "18-75 years").
@immutable
class AgeRange extends StructuredValue {
  const AgeRange({this.minYears, this.maxYears});

  final int? minYears;
  final int? maxYears;

  @override
  String toString() {
    if (minYears != null && maxYears != null) {
      return 'Age $minYears-$maxYears years';
    } else if (minYears != null) {
      return 'Age ≥$minYears years';
    } else if (maxYears != null) {
      return 'Age ≤$maxYears years';
    }
    return 'Age (unspecified)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AgeRange &&
          minYears == other.minYears &&
          maxYears == other.maxYears;

  @override
  int get hashCode => Object.hash(minYears, maxYears);
}

/// Lab test requirement (e.g., "ANC ≥1500/μL").
@immutable
class LabRequirement extends StructuredValue {
  const LabRequirement({
    required this.loincCode,
    required this.displayName,
    required this.comparator,
    required this.value,
    this.unit,
  });

  final String loincCode;
  final String displayName;
  final Comparator comparator;
  final double value;
  final String? unit;

  @override
  String toString() =>
      '$displayName ${comparator.symbol} $value${unit != null ? ' $unit' : ''}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LabRequirement &&
          loincCode == other.loincCode &&
          comparator == other.comparator &&
          value == other.value &&
          unit == other.unit;

  @override
  int get hashCode => Object.hash(loincCode, comparator, value, unit);
}

/// Comparator for lab/numeric requirements.
enum Comparator {
  greaterThan('>'),
  greaterOrEqual('≥'),
  lessThan('<'),
  lessOrEqual('≤'),
  equalTo('=');

  const Comparator(this.symbol);
  final String symbol;
}

/// Cancer staging requirement (e.g., "Stage III or IV").
@immutable
class StagingRequirement extends StructuredValue {
  const StagingRequirement({
    required this.acceptedStages,
    this.stagingSystem = 'AJCC',
  });

  final List<String> acceptedStages;
  final String stagingSystem;

  @override
  String toString() => '$stagingSystem Stage ${acceptedStages.join(', ')}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StagingRequirement &&
          stagingSystem == other.stagingSystem &&
          _listEquals(acceptedStages, other.acceptedStages);

  @override
  int get hashCode =>
      Object.hash(stagingSystem, Object.hashAll(acceptedStages));
}

/// Biomarker requirement (e.g., "HER2 positive", "PD-L1 ≥1%").
@immutable
class BiomarkerRequirement extends StructuredValue {
  const BiomarkerRequirement({
    required this.biomarkerName,
    this.status,
    this.threshold,
    this.comparator,
  });

  final String biomarkerName;
  final String? status; // "positive", "negative", "amplified", etc.
  final double? threshold;
  final Comparator? comparator;

  @override
  String toString() {
    final parts = <String>[biomarkerName];
    if (status != null) parts.add(status!);
    if (threshold != null && comparator != null) {
      parts.add('${comparator!.symbol}$threshold');
    }
    return parts.join(' ');
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BiomarkerRequirement &&
          biomarkerName == other.biomarkerName &&
          status == other.status &&
          threshold == other.threshold &&
          comparator == other.comparator;

  @override
  int get hashCode =>
      Object.hash(biomarkerName, status, threshold, comparator);
}

/// ECOG performance status requirement (e.g., "ECOG ≤2").
@immutable
class EcogRequirement extends StructuredValue {
  const EcogRequirement({required this.maxScore});

  final int maxScore;

  @override
  String toString() => 'ECOG ≤$maxScore';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EcogRequirement && maxScore == other.maxScore;

  @override
  int get hashCode => maxScore.hashCode;
}

/// Prior therapy requirement (e.g., "≥2 prior lines of therapy").
@immutable
class TherapyRequirement extends StructuredValue {
  const TherapyRequirement({
    this.therapyNames = const [],
    this.timing,
    this.lineCount,
  });

  final List<String> therapyNames;
  final String? timing; // "prior", "within 4 weeks", etc.
  final int? lineCount;

  @override
  String toString() {
    final parts = <String>[];
    if (lineCount != null) parts.add('≥$lineCount lines');
    if (therapyNames.isNotEmpty) parts.add(therapyNames.join(', '));
    if (timing != null) parts.add(timing!);
    return parts.isEmpty ? 'Therapy requirement' : parts.join(' ');
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TherapyRequirement &&
          timing == other.timing &&
          lineCount == other.lineCount &&
          _listEquals(therapyNames, other.therapyNames);

  @override
  int get hashCode =>
      Object.hash(timing, lineCount, Object.hashAll(therapyNames));
}

/// Diagnosis requirement with coded values.
@immutable
class DiagnosisRequirement extends StructuredValue {
  const DiagnosisRequirement({
    this.icdCodes = const [],
    this.snomedCodes = const [],
    this.description,
  });

  final List<String> icdCodes;
  final List<String> snomedCodes;
  final String? description;

  @override
  String toString() => description ?? 'Diagnosis requirement';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DiagnosisRequirement &&
          _listEquals(icdCodes, other.icdCodes) &&
          _listEquals(snomedCodes, other.snomedCodes);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(icdCodes), Object.hashAll(snomedCodes));
}

/// Organ function requirement (cardiac, renal, hepatic, etc.).
@immutable
class OrganFunctionRequirement extends StructuredValue {
  const OrganFunctionRequirement({
    required this.organ,
    this.specificLabs = const [],
  });

  final String organ; // "cardiac", "renal", "hepatic"
  final List<LabRequirement> specificLabs;

  @override
  String toString() => 'Adequate $organ function';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrganFunctionRequirement && organ == other.organ;

  @override
  int get hashCode => organ.hashCode;
}

/// Criterion that could not be parsed into a structured form.
@immutable
class UnstructuredCriterion extends StructuredValue {
  const UnstructuredCriterion({required this.normalizedText});

  final String normalizedText;

  @override
  String toString() => normalizedText;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnstructuredCriterion &&
          normalizedText == other.normalizedText;

  @override
  int get hashCode => normalizedText.hashCode;
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
