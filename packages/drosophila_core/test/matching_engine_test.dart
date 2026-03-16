import 'package:drosophila_core/drosophila_core.dart';
import 'package:test/test.dart';

void main() {
  late MatchingEngine engine;

  setUp(() {
    engine = MatchingEngine();
  });

  PatientProfile createTestPatient({
    int? age,
    PatientSex? sex,
    List<LabResult> labs = const [],
    PerformanceStatus? performanceStatus,
    List<StagingInfo> staging = const [],
    List<BiomarkerResult> biomarkers = const [],
    List<MedicationInfo> medications = const [],
    int? priorLinesOfTherapy,
  }) {
    return PatientProfile(
      patientId: 'test-patient',
      age: age,
      sex: sex,
      labResults: labs,
      performanceStatus: performanceStatus,
      staging: staging,
      biomarkers: biomarkers,
      medications: medications,
      priorLinesOfTherapy: priorLinesOfTherapy,
    );
  }

  TrialModel createTestTrial({
    List<StructuredCriterion> inclusion = const [],
    List<StructuredCriterion> exclusion = const [],
  }) {
    return TrialModel(
      nctId: 'NCT00000001',
      title: 'Test Trial',
      inclusionCriteria: inclusion,
      exclusionCriteria: exclusion,
    );
  }

  group('MatchingEngine', () {
    test('matches age criterion - met', () {
      final trial = createTestTrial(
        inclusion: [
          const StructuredCriterion(
            rawText: 'Age ≥18 years',
            category: CriterionCategory.demographics,
            isExclusion: false,
            structuredValue: AgeRange(minYears: 18),
            confidence: 0.95,
          ),
        ],
      );
      final patient = createTestPatient(age: 45);

      final result = engine.match(trial, patient);
      expect(result.criterionResults.first.verdict, MatchVerdict.met);
    });

    test('matches age criterion - not met', () {
      final trial = createTestTrial(
        inclusion: [
          const StructuredCriterion(
            rawText: 'Age ≥18 years',
            category: CriterionCategory.demographics,
            isExclusion: false,
            structuredValue: AgeRange(minYears: 18),
            confidence: 0.95,
          ),
        ],
      );
      final patient = createTestPatient(age: 16);

      final result = engine.match(trial, patient);
      expect(result.criterionResults.first.verdict, MatchVerdict.notMet);
    });

    test('matches ECOG criterion', () {
      final trial = createTestTrial(
        inclusion: [
          const StructuredCriterion(
            rawText: 'ECOG ≤2',
            category: CriterionCategory.performanceStatus,
            isExclusion: false,
            structuredValue: EcogRequirement(maxScore: 2),
            confidence: 0.95,
          ),
        ],
      );
      final patient = createTestPatient(
        performanceStatus: const PerformanceStatus(score: 1),
      );

      final result = engine.match(trial, patient);
      expect(result.criterionResults.first.verdict, MatchVerdict.met);
    });

    test('matches lab criterion', () {
      final trial = createTestTrial(
        inclusion: [
          const StructuredCriterion(
            rawText: 'ANC ≥1500/μL',
            category: CriterionCategory.labs,
            isExclusion: false,
            structuredValue: LabRequirement(
              loincCode: '751-8',
              displayName: 'ANC',
              comparator: Comparator.greaterOrEqual,
              value: 1500,
              unit: 'cells/uL',
            ),
            confidence: 0.9,
          ),
        ],
      );
      final patient = createTestPatient(
        labs: [
          const LabResult(
            name: 'ANC',
            loincCode: '751-8',
            value: 2000,
            unit: 'cells/uL',
          ),
        ],
      );

      final result = engine.match(trial, patient);
      expect(result.criterionResults.first.verdict, MatchVerdict.met);
    });

    test('returns indeterminate for missing data', () {
      final trial = createTestTrial(
        inclusion: [
          const StructuredCriterion(
            rawText: 'ECOG ≤2',
            category: CriterionCategory.performanceStatus,
            isExclusion: false,
            structuredValue: EcogRequirement(maxScore: 2),
            confidence: 0.95,
          ),
        ],
      );
      final patient = createTestPatient();

      final result = engine.match(trial, patient);
      expect(
        result.criterionResults.first.verdict,
        MatchVerdict.indeterminate,
      );
    });

    test('handles exclusion criteria', () {
      final trial = createTestTrial(
        exclusion: [
          const StructuredCriterion(
            rawText: 'Age >75 years',
            category: CriterionCategory.demographics,
            isExclusion: true,
            structuredValue: AgeRange(minYears: 75),
            confidence: 0.95,
          ),
        ],
      );
      // Patient is 80, so the exclusion applies (minYears: 75 is met)
      // isExclusion inverts: met becomes notMet
      final patient = createTestPatient(age: 80);

      final result = engine.match(trial, patient);
      expect(result.criterionResults.first.verdict, MatchVerdict.notMet);
    });

    test('scores multiple criteria correctly', () {
      final trial = createTestTrial(
        inclusion: [
          const StructuredCriterion(
            rawText: 'Age ≥18 years',
            category: CriterionCategory.demographics,
            isExclusion: false,
            structuredValue: AgeRange(minYears: 18),
            confidence: 0.95,
          ),
          const StructuredCriterion(
            rawText: 'ECOG ≤2',
            category: CriterionCategory.performanceStatus,
            isExclusion: false,
            structuredValue: EcogRequirement(maxScore: 2),
            confidence: 0.95,
          ),
        ],
      );
      final patient = createTestPatient(
        age: 45,
        performanceStatus: const PerformanceStatus(score: 1),
      );

      final result = engine.match(trial, patient);
      expect(result.verdict, MatchVerdict.met);
      expect(result.score, 1.0);
      expect(result.metCount, 2);
    });

    test('ranks multiple trials', () {
      final trial1 = createTestTrial(
        inclusion: [
          const StructuredCriterion(
            rawText: 'Age ≥18 years',
            category: CriterionCategory.demographics,
            isExclusion: false,
            structuredValue: AgeRange(minYears: 18),
            confidence: 0.95,
          ),
        ],
      );
      final trial2 = TrialModel(
        nctId: 'NCT00000002',
        title: 'Test Trial 2',
        inclusionCriteria: [
          const StructuredCriterion(
            rawText: 'Age ≥50 years',
            category: CriterionCategory.demographics,
            isExclusion: false,
            structuredValue: AgeRange(minYears: 50),
            confidence: 0.95,
          ),
        ],
      );

      final patient = createTestPatient(age: 45);
      final results = engine.matchAll([trial1, trial2], patient);

      // trial1 should rank higher (met) vs trial2 (not met)
      expect(results.first.trial.nctId, 'NCT00000001');
      expect(results.first.verdict, MatchVerdict.met);
      expect(results.last.verdict, MatchVerdict.notMet);
    });
  });

  group('TherapyMatcher — line of therapy', () {
    test('inclusion met when patient has enough prior lines', () {
      final trial = createTestTrial(
        inclusion: [
          const StructuredCriterion(
            rawText: '≥2 prior lines of systemic therapy',
            category: CriterionCategory.priorTherapy,
            isExclusion: false,
            structuredValue: TherapyRequirement(lineCount: 2),
            confidence: 0.9,
          ),
        ],
      );
      final patient = createTestPatient(priorLinesOfTherapy: 3);
      final result = engine.match(trial, patient);
      expect(result.criterionResults.first.verdict, MatchVerdict.met);
    });

    test('inclusion not met when patient has fewer prior lines', () {
      final trial = createTestTrial(
        inclusion: [
          const StructuredCriterion(
            rawText: '≥2 prior lines of systemic therapy',
            category: CriterionCategory.priorTherapy,
            isExclusion: false,
            structuredValue: TherapyRequirement(lineCount: 2),
            confidence: 0.9,
          ),
        ],
      );
      final patient = createTestPatient(priorLinesOfTherapy: 1);
      final result = engine.match(trial, patient);
      expect(result.criterionResults.first.verdict, MatchVerdict.notMet);
    });

    test('indeterminate when line count unknown', () {
      final trial = createTestTrial(
        inclusion: [
          const StructuredCriterion(
            rawText: '≥2 prior lines of systemic therapy',
            category: CriterionCategory.priorTherapy,
            isExclusion: false,
            structuredValue: TherapyRequirement(lineCount: 2),
            confidence: 0.9,
          ),
        ],
      );
      final patient = createTestPatient();
      final result = engine.match(trial, patient);
      expect(
        result.criterionResults.first.verdict,
        MatchVerdict.indeterminate,
      );
    });

    test('exclusion not met when patient exceeds line count', () {
      final trial = createTestTrial(
        exclusion: [
          const StructuredCriterion(
            rawText: 'No more than 3 prior lines of therapy',
            category: CriterionCategory.priorTherapy,
            isExclusion: true,
            structuredValue: TherapyRequirement(lineCount: 3),
            confidence: 0.9,
          ),
        ],
      );
      final patient = createTestPatient(priorLinesOfTherapy: 4);
      final result = engine.match(trial, patient);
      expect(result.criterionResults.first.verdict, MatchVerdict.notMet);
    });

    test('matches specific therapy names', () {
      final trial = createTestTrial(
        inclusion: [
          const StructuredCriterion(
            rawText: 'Prior platinum-based chemotherapy',
            category: CriterionCategory.priorTherapy,
            isExclusion: false,
            structuredValue: TherapyRequirement(
              therapyNames: ['carboplatin'],
            ),
            confidence: 0.9,
          ),
        ],
      );
      final patient = createTestPatient(
        medications: [
          const MedicationInfo(name: 'Carboplatin', status: 'completed'),
        ],
      );
      final result = engine.match(trial, patient);
      expect(result.criterionResults.first.verdict, MatchVerdict.met);
    });
  });

  group('TrialScorer', () {
    late TrialScorer scorer;

    setUp(() {
      scorer = TrialScorer();
    });

    test('scores all met as 1.0', () {
      final results = [
        CriterionMatchResult(
          criterion: const StructuredCriterion(
            rawText: 'test',
            category: CriterionCategory.demographics,
            isExclusion: false,
          ),
          verdict: MatchVerdict.met,
        ),
      ];
      expect(scorer.score(results), 1.0);
    });

    test('scores empty as 0', () {
      expect(scorer.score([]), 0);
    });
  });
}
