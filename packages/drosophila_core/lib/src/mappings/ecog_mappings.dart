/// ECOG and Karnofsky performance status codes and conversion.
library;

/// LOINC code for ECOG performance status.
const String ecogLoincCode = '89247-1';

/// LOINC code for Karnofsky performance status.
const String karnofskyLoincCode = '89243-0';

/// mCODE profile URL for ECOG performance status.
const String mcodeEcogProfile =
    'http://hl7.org/fhir/us/mcode/StructureDefinition/mcode-ecog-performance-status';

/// mCODE profile URL for Karnofsky performance status.
const String mcodeKarnofskyProfile =
    'http://hl7.org/fhir/us/mcode/StructureDefinition/mcode-karnofsky-performance-status';

/// ECOG score descriptions.
const Map<int, String> ecogDescriptions = {
  0: 'Fully active, able to carry on all pre-disease performance '
      'without restriction',
  1: 'Restricted in physically strenuous activity but ambulatory',
  2: 'Ambulatory and capable of all selfcare but unable to carry out '
      'any work activities',
  3: 'Capable of only limited selfcare; confined to bed or chair more '
      'than 50% of waking hours',
  4: 'Completely disabled; totally confined to bed or chair',
  5: 'Dead',
};

/// Karnofsky to ECOG conversion table.
///
/// Maps Karnofsky score ranges to approximate ECOG scores.
const List<KarnofskyEcogEntry> karnofskyToEcog = [
  KarnofskyEcogEntry(karnofskyMin: 90, karnofskyMax: 100, ecog: 0),
  KarnofskyEcogEntry(karnofskyMin: 70, karnofskyMax: 80, ecog: 1),
  KarnofskyEcogEntry(karnofskyMin: 50, karnofskyMax: 60, ecog: 2),
  KarnofskyEcogEntry(karnofskyMin: 30, karnofskyMax: 40, ecog: 3),
  KarnofskyEcogEntry(karnofskyMin: 0, karnofskyMax: 20, ecog: 4),
];

/// A single entry in the Karnofsky-to-ECOG conversion table.
class KarnofskyEcogEntry {
  const KarnofskyEcogEntry({
    required this.karnofskyMin,
    required this.karnofskyMax,
    required this.ecog,
  });

  final int karnofskyMin;
  final int karnofskyMax;
  final int ecog;
}
