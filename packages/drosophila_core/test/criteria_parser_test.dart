import 'package:drosophila_core/drosophila_core.dart';
import 'package:test/test.dart';

void main() {
  late CriteriaParser parser;

  setUp(() {
    parser = CriteriaParser();
  });

  group('CriteriaParser end-to-end', () {
    test('parses age criterion', () {
      final result = parser.parseCriterion(
        const RawCriterion(text: 'Age ≥18 years', isExclusion: false),
      );
      expect(result.category, CriterionCategory.demographics);
      expect(result.structuredValue, isA<AgeRange>());
      expect((result.structuredValue! as AgeRange).minYears, 18);
      expect(result.confidence, greaterThan(0.9));
    });

    test('parses ECOG criterion', () {
      final result = parser.parseCriterion(
        const RawCriterion(
          text: 'ECOG performance status of 0 or 1',
          isExclusion: false,
        ),
      );
      expect(result.category, CriterionCategory.performanceStatus);
      expect(result.structuredValue, isA<EcogRequirement>());
      expect((result.structuredValue! as EcogRequirement).maxScore, 1);
    });

    test('parses lab criterion with ULN', () {
      final result = parser.parseCriterion(
        const RawCriterion(
          text: 'AST ≤2.5 x ULN',
          isExclusion: false,
        ),
      );
      expect(result.category, CriterionCategory.labs);
      expect(result.structuredValue, isA<LabRequirement>());
      final lab = result.structuredValue! as LabRequirement;
      expect(lab.value, 2.5);
      expect(lab.unit, 'x ULN');
    });

    test('parses staging criterion', () {
      final result = parser.parseCriterion(
        const RawCriterion(
          text: 'Stage III or Stage IV non-small cell lung cancer',
          isExclusion: false,
        ),
      );
      expect(result.category, CriterionCategory.staging);
      expect(result.structuredValue, isA<StagingRequirement>());
    });

    test('parses biomarker criterion', () {
      final result = parser.parseCriterion(
        const RawCriterion(
          text: 'HER2 positive breast cancer',
          isExclusion: false,
        ),
      );
      expect(result.category, CriterionCategory.biomarkers);
      expect(result.structuredValue, isA<BiomarkerRequirement>());
      final bio = result.structuredValue! as BiomarkerRequirement;
      expect(bio.biomarkerName, 'HER2');
      expect(bio.status, 'positive');
    });

    test('marks consent criteria as skip', () {
      final result = parser.parseCriterion(
        const RawCriterion(
          text: 'Willing and able to provide informed consent',
          isExclusion: false,
        ),
      );
      expect(result.category, CriterionCategory.consent);
    });

    test('marks unclassifiable as other', () {
      final result = parser.parseCriterion(
        const RawCriterion(
          text: 'Some completely novel requirement that matches nothing',
          isExclusion: false,
        ),
      );
      expect(result.category, CriterionCategory.other);
      expect(result.confidence, lessThan(0.5));
    });

    test('parseAll handles multiple criteria', () {
      final results = parser.parseAll([
        const RawCriterion(text: 'Age ≥18 years', isExclusion: false),
        const RawCriterion(text: 'ECOG 0-2', isExclusion: false),
        const RawCriterion(text: 'No HIV infection', isExclusion: true),
      ]);
      expect(results, hasLength(3));
      expect(results[0].category, CriterionCategory.demographics);
      expect(results[1].category, CriterionCategory.performanceStatus);
      expect(results[2].category, CriterionCategory.infection);
      expect(results[2].isExclusion, isTrue);
    });
  });
}
