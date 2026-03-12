import 'package:drosophila_core/drosophila_core.dart';
import 'package:drosophila_core/src/parser/extractors/age_extractor.dart';
import 'package:drosophila_core/src/parser/extractors/biomarker_extractor.dart';
import 'package:drosophila_core/src/parser/extractors/ecog_extractor.dart';
import 'package:drosophila_core/src/parser/extractors/lab_extractor.dart';
import 'package:drosophila_core/src/parser/extractors/staging_extractor.dart';
import 'package:test/test.dart';

void main() {
  group('AgeExtractor', () {
    final extractor = AgeExtractor();

    test('extracts minimum age', () {
      final result = extractor.extract('Age ≥18 years') as AgeRange?;
      expect(result, isNotNull);
      expect(result!.minYears, 18);
      expect(result.maxYears, isNull);
    });

    test('extracts age range', () {
      final result = extractor.extract('18 to 75 years of age') as AgeRange?;
      expect(result, isNotNull);
      expect(result!.minYears, 18);
      expect(result.maxYears, 75);
    });

    test('extracts maximum age', () {
      final result = extractor.extract('Age ≤65 years') as AgeRange?;
      expect(result, isNotNull);
      expect(result!.maxYears, 65);
    });
  });

  group('EcogExtractor', () {
    final extractor = EcogExtractor();

    test('extracts ECOG score', () {
      final result =
          extractor.extract('ECOG performance status ≤2') as EcogRequirement?;
      expect(result, isNotNull);
      expect(result!.maxScore, 2);
    });

    test('extracts ECOG range', () {
      final result =
          extractor.extract('ECOG performance status 0-1') as EcogRequirement?;
      expect(result, isNotNull);
      expect(result!.maxScore, 1);
    });

    test('extracts ECOG "or" pattern', () {
      final result = extractor.extract('ECOG 0 or 1') as EcogRequirement?;
      expect(result, isNotNull);
      expect(result!.maxScore, 1);
    });

    test('extracts Karnofsky and converts', () {
      final result =
          extractor.extract('Karnofsky score >=70') as EcogRequirement?;
      expect(result, isNotNull);
      expect(result!.maxScore, 1);
    });
  });

  group('LabExtractor', () {
    final extractor = LabExtractor();

    test('extracts ANC requirement', () {
      final result =
          extractor.extract('ANC >=1500 cells/uL') as LabRequirement?;
      expect(result, isNotNull);
      expect(result!.loincCode, '751-8');
      expect(result.comparator, Comparator.greaterOrEqual);
      expect(result.value, 1500);
    });

    test('extracts hemoglobin requirement', () {
      final result =
          extractor.extract('Hemoglobin >=9.0 g/dL') as LabRequirement?;
      expect(result, isNotNull);
      expect(result!.loincCode, '718-7');
      expect(result.value, 9.0);
    });

    test('extracts ULN-based requirement', () {
      final result =
          extractor.extract('AST ≤2.5 x ULN') as LabRequirement?;
      expect(result, isNotNull);
      expect(result!.loincCode, '1920-8');
      expect(result.value, 2.5);
      expect(result.unit, 'x ULN');
    });
  });

  group('StagingExtractor', () {
    final extractor = StagingExtractor();

    test('extracts single stage', () {
      final result =
          extractor.extract('Stage IV breast cancer') as StagingRequirement?;
      expect(result, isNotNull);
      expect(result!.acceptedStages, contains('IV'));
    });

    test('extracts stage range', () {
      final result = extractor.extract('Stage III to IV disease')
          as StagingRequirement?;
      expect(result, isNotNull);
      expect(result!.acceptedStages, containsAll(['III', 'IV']));
    });

    test('extracts metastatic', () {
      final result =
          extractor.extract('Metastatic disease') as StagingRequirement?;
      expect(result, isNotNull);
      expect(result!.acceptedStages, contains('IV'));
    });
  });

  group('BiomarkerExtractor', () {
    final extractor = BiomarkerExtractor();

    test('extracts HER2 status', () {
      final result =
          extractor.extract('HER2 positive') as BiomarkerRequirement?;
      expect(result, isNotNull);
      expect(result!.biomarkerName, 'HER2');
      expect(result.status, 'positive');
    });

    test('extracts PD-L1 with threshold', () {
      final result =
          extractor.extract('PD-L1 TPS >=1%') as BiomarkerRequirement?;
      expect(result, isNotNull);
      expect(result!.biomarkerName, contains('PD-L1'));
      expect(result.threshold, 1.0);
    });

    test('extracts triple negative', () {
      final result = extractor.extract('Triple-negative breast cancer')
          as BiomarkerRequirement?;
      expect(result, isNotNull);
      expect(result!.biomarkerName, 'Triple Negative');
      expect(result.status, 'negative');
    });
  });
}
