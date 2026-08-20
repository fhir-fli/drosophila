import 'package:drosophila_core/drosophila_core.dart';
import 'package:test/test.dart';

void main() {
  group('PatientExtractService', () {
    group('isIcd10Cancer', () {
      test('C00-C96 are malignant neoplasms', () {
        expect(PatientExtractService.isIcd10Cancer('C50.9', null), isTrue);
        expect(PatientExtractService.isIcd10Cancer('C34.1', null), isTrue);
        expect(PatientExtractService.isIcd10Cancer('C18.0', null), isTrue);
        expect(PatientExtractService.isIcd10Cancer('C61', null), isTrue);
        expect(PatientExtractService.isIcd10Cancer('C00.0', null), isTrue);
        expect(PatientExtractService.isIcd10Cancer('C96', null), isTrue);
      });

      test('C97+ is not a valid cancer range', () {
        expect(PatientExtractService.isIcd10Cancer('C97', null), isFalse);
        expect(PatientExtractService.isIcd10Cancer('C99', null), isFalse);
      });

      test('D00-D09 are in situ neoplasms', () {
        expect(PatientExtractService.isIcd10Cancer('D00.0', null), isTrue);
        expect(PatientExtractService.isIcd10Cancer('D05.1', null), isTrue);
        expect(PatientExtractService.isIcd10Cancer('D09.0', null), isTrue);
      });

      test('D10-D36 are not cancer', () {
        expect(PatientExtractService.isIcd10Cancer('D10.0', null), isFalse);
        expect(PatientExtractService.isIcd10Cancer('D25.0', null), isFalse);
        expect(PatientExtractService.isIcd10Cancer('D36.0', null), isFalse);
      });

      test('D37-D48 are uncertain behavior neoplasms', () {
        expect(PatientExtractService.isIcd10Cancer('D37.0', null), isTrue);
        expect(PatientExtractService.isIcd10Cancer('D45', null), isTrue);
        expect(PatientExtractService.isIcd10Cancer('D48.0', null), isTrue);
      });

      test('D49+ is not in cancer range', () {
        expect(PatientExtractService.isIcd10Cancer('D49.0', null), isFalse);
        expect(PatientExtractService.isIcd10Cancer('D50', null), isFalse);
      });

      test('non-cancer codes are rejected', () {
        expect(PatientExtractService.isIcd10Cancer('E11.9', null), isFalse);
        expect(PatientExtractService.isIcd10Cancer('I10', null), isFalse);
        expect(PatientExtractService.isIcd10Cancer('J44.1', null), isFalse);
      });

      test('respects system URI for ICD', () {
        // ICD system URIs should match
        expect(
          PatientExtractService.isIcd10Cancer(
            'C50.9',
            'http://hl7.org/fhir/sid/icd-10-cm',
          ),
          isTrue,
        );
        expect(
          PatientExtractService.isIcd10Cancer(
            'C50.9',
            'urn:oid:2.16.840.1.113883.6.90',
          ),
          isTrue,
        );
        // Non-ICD system should reject
        expect(
          PatientExtractService.isIcd10Cancer(
            'C50.9',
            'http://snomed.info/sct',
          ),
          isFalse,
        );
      });

      test('handles lowercase codes', () {
        expect(PatientExtractService.isIcd10Cancer('c50.9', null), isTrue);
        expect(PatientExtractService.isIcd10Cancer('d05.1', null), isTrue);
      });

      test('rejects too-short codes', () {
        expect(PatientExtractService.isIcd10Cancer('C5', null), isFalse);
        expect(PatientExtractService.isIcd10Cancer('C', null), isFalse);
        expect(PatientExtractService.isIcd10Cancer('', null), isFalse);
      });
    });

    group('isSnomedCancer', () {
      test('recognizes common cancer SNOMED codes', () {
        // Breast
        expect(
          PatientExtractService.isSnomedCancer('254837009', null),
          isTrue,
        );
        // Lung (NSCLC)
        expect(
          PatientExtractService.isSnomedCancer('254637007', null),
          isTrue,
        );
        // Colorectal
        expect(
          PatientExtractService.isSnomedCancer('109838007', null),
          isTrue,
        );
        // AML
        expect(
          PatientExtractService.isSnomedCancer('91861009', null),
          isTrue,
        );
        // Glioblastoma
        expect(
          PatientExtractService.isSnomedCancer('404041003', null),
          isTrue,
        );
        // Triple negative breast cancer
        expect(
          PatientExtractService.isSnomedCancer('706970001', null),
          isTrue,
        );
      });

      test('rejects non-cancer SNOMED codes', () {
        expect(
          PatientExtractService.isSnomedCancer('44054006', null), // diabetes
          isFalse,
        );
        expect(
          PatientExtractService.isSnomedCancer(
              '38341003', null), // hypertension
          isFalse,
        );
      });

      test('respects system URI for SNOMED', () {
        expect(
          PatientExtractService.isSnomedCancer(
            '254837009',
            'http://snomed.info/sct',
          ),
          isTrue,
        );
        expect(
          PatientExtractService.isSnomedCancer(
            '254837009',
            'urn:oid:2.16.840.1.113883.6.96',
          ),
          isTrue,
        );
        // Non-SNOMED system should reject
        expect(
          PatientExtractService.isSnomedCancer(
            '254837009',
            'http://hl7.org/fhir/sid/icd-10-cm',
          ),
          isFalse,
        );
      });

      test('null system allows match', () {
        expect(
          PatientExtractService.isSnomedCancer('363346000', null),
          isTrue,
        );
      });
    });

    group('staging model', () {
      test('StagingInfo holds T/N/M components', () {
        const staging = StagingInfo(
          stage: 'Stage IIIA',
          tCategory: 'T2',
          nCategory: 'N1',
          mCategory: 'M0',
          system: 'clinical',
        );

        expect(staging.stage, 'Stage IIIA');
        expect(staging.tCategory, 'T2');
        expect(staging.nCategory, 'N1');
        expect(staging.mCategory, 'M0');
        expect(staging.system, 'clinical');
      });

      test('StagingInfo works with stage only', () {
        const staging = StagingInfo(
          stage: 'Stage IV',
          system: 'pathological',
        );

        expect(staging.stage, 'Stage IV');
        expect(staging.tCategory, isNull);
      });

      test('StagingInfo works with T/N/M only', () {
        const staging = StagingInfo(
          tCategory: 'T3',
          nCategory: 'N2',
          mCategory: 'M1',
          system: 'pathological',
        );

        expect(staging.stage, isNull);
        expect(staging.tCategory, 'T3');
      });
    });

    group('performance status', () {
      test('Karnofsky to ECOG conversion', () {
        expect(
          const PerformanceStatus(
            score: 90,
            system: PerformanceStatusSystem.karnofsky,
          ).ecogEquivalent,
          0,
        );
        expect(
          const PerformanceStatus(
            score: 70,
            system: PerformanceStatusSystem.karnofsky,
          ).ecogEquivalent,
          1,
        );
        expect(
          const PerformanceStatus(
            score: 50,
            system: PerformanceStatusSystem.karnofsky,
          ).ecogEquivalent,
          2,
        );
        expect(
          const PerformanceStatus(
            score: 30,
            system: PerformanceStatusSystem.karnofsky,
          ).ecogEquivalent,
          3,
        );
        expect(
          const PerformanceStatus(
            score: 10,
            system: PerformanceStatusSystem.karnofsky,
          ).ecogEquivalent,
          4,
        );
      });

      test('ECOG returns score directly', () {
        expect(
          const PerformanceStatus(
            score: 2,
            system: PerformanceStatusSystem.ecog,
          ).ecogEquivalent,
          2,
        );
      });
    });
  });
}
