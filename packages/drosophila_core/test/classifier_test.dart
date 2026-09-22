import 'package:drosophila_core/drosophila_core.dart';
import 'package:test/test.dart';

void main() {
  group('CriterionClassifier', () {
    group('demographics', () {
      test('classifies age criteria', () {
        expect(
          CriterionClassifier.classify('Age ≥18 years'),
          CriterionCategory.demographics,
        );
        expect(
          CriterionClassifier.classify(
            'Patients must be 18 years of age or older',
          ),
          CriterionCategory.demographics,
        );
        expect(
          CriterionClassifier.classify('Male or female, 18-75 years old'),
          CriterionCategory.demographics,
        );
      });

      test('classifies sex/gender criteria', () {
        expect(
          CriterionClassifier.classify('Female patients only'),
          CriterionCategory.demographics,
        );
      });
    });

    group('labs', () {
      test('classifies common lab criteria', () {
        expect(
          CriterionClassifier.classify('ANC ≥1500/μL'),
          CriterionCategory.labs,
        );
        expect(
          CriterionClassifier.classify('Hemoglobin ≥9.0 g/dL'),
          CriterionCategory.labs,
        );
        expect(
          CriterionClassifier.classify('Serum creatinine ≤1.5 x ULN'),
          CriterionCategory.labs,
        );
        expect(
          CriterionClassifier.classify('Adequate hepatic function'),
          CriterionCategory.labs,
        );
        expect(
          CriterionClassifier.classify('Total bilirubin ≤1.5 mg/dL'),
          CriterionCategory.labs,
        );
      });
    });

    group('staging', () {
      test('classifies staging criteria', () {
        expect(
          CriterionClassifier.classify('Stage III or IV breast cancer'),
          CriterionCategory.staging,
        );
        expect(
          CriterionClassifier.classify(
            'Locally advanced or metastatic disease',
          ),
          CriterionCategory.staging,
        );
        expect(
          CriterionClassifier.classify('Unresectable Stage IIIB-IV NSCLC'),
          CriterionCategory.staging,
        );
      });
    });

    group('biomarkers', () {
      test('classifies biomarker criteria', () {
        expect(
          CriterionClassifier.classify('HER2 positive breast cancer'),
          CriterionCategory.biomarkers,
        );
        expect(
          CriterionClassifier.classify('PD-L1 TPS ≥1%'),
          CriterionCategory.biomarkers,
        );
        expect(
          CriterionClassifier.classify('BRCA1/2 mutation'),
          CriterionCategory.biomarkers,
        );
        expect(
          CriterionClassifier.classify('Triple-negative breast cancer'),
          CriterionCategory.biomarkers,
        );
      });
    });

    group('performance status', () {
      test('classifies ECOG criteria', () {
        expect(
          CriterionClassifier.classify('ECOG performance status 0-2'),
          CriterionCategory.performanceStatus,
        );
        expect(
          CriterionClassifier.classify('Karnofsky score ≥70'),
          CriterionCategory.performanceStatus,
        );
      });
    });

    group('prior therapy', () {
      test('classifies therapy criteria', () {
        expect(
          CriterionClassifier.classify('At least 2 prior lines of therapy'),
          CriterionCategory.priorTherapy,
        );
        expect(
          CriterionClassifier.classify(
            'Prior treatment with checkpoint inhibitor',
          ),
          CriterionCategory.priorTherapy,
        );
        expect(
          CriterionClassifier.classify('No prior chemotherapy'),
          CriterionCategory.priorTherapy,
        );
      });
    });

    group('cardiac', () {
      test('classifies cardiac criteria', () {
        expect(
          CriterionClassifier.classify('LVEF ≥50% by echocardiogram'),
          CriterionCategory.cardiac,
        );
        expect(
          CriterionClassifier.classify('QTc interval ≤470 ms'),
          CriterionCategory.cardiac,
        );
      });
    });

    group('infection', () {
      test('classifies infection criteria', () {
        expect(
          CriterionClassifier.classify('No known HIV infection'),
          CriterionCategory.infection,
        );
        expect(
          CriterionClassifier.classify('Negative for hepatitis B and C'),
          CriterionCategory.infection,
        );
      });
    });

    group('pregnancy', () {
      test('classifies pregnancy criteria', () {
        expect(
          CriterionClassifier.classify('Not pregnant or breastfeeding'),
          CriterionCategory.pregnancy,
        );
        expect(
          CriterionClassifier.classify(
            'Women of childbearing potential must use contraception',
          ),
          CriterionCategory.pregnancy,
        );
      });
    });

    group('consent', () {
      test('classifies consent criteria', () {
        expect(
          CriterionClassifier.classify(
            'Willing and able to provide informed consent',
          ),
          CriterionCategory.consent,
        );
        expect(
          CriterionClassifier.classify(
            'Ability to comply with study procedures',
          ),
          CriterionCategory.consent,
        );
      });
    });

    group('CNS', () {
      test('classifies CNS criteria', () {
        expect(
          CriterionClassifier.classify('No active brain metastases'),
          CriterionCategory.cns,
        );
      });
    });
  });
}
