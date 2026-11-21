# Drosophila

Clinical trial matching engine for cancer patients. A FHIR-native SMART on FHIR app that runs inside Epic, pulls structured patient data via FHIR APIs, compares it against parsed eligibility criteria from ClinicalTrials.gov, and surfaces ranked trial matches at the point of care.

## Why "Drosophila"?

*Drosophila melanogaster* (the common fruit fly) is the most studied model organism in genetics research. This project matches cancer patients to the trials that advance that research.

## How It Works

```
ClinicalTrials.gov (FHIR API)     Epic FHIR Server (SMART on FHIR)
         │                                    │
         ▼                                    ▼
  TrialIngestService              PatientExtractService
         │                                    │
         ▼                                    ▼
  CriteriaParser                       PatientProfile
  (classify → extract)                (mCODE-aligned)
         │                                    │
         ▼                                    │
     TrialModel ──────► MatchingEngine ◄──────┘
                              │
                              ▼
                    Ranked TrialMatchResults
                    (met / notMet / indeterminate)
```

**The core insight:** ClinicalTrials.gov provides FHIR output (`?format=fhir.json`) with eligibility criteria split into individual `Group.characteristic` entries. About 64% of cancer trial criteria are machine-matchable (demographics, labs, ECOG, staging, biomarkers, prior therapy, cardiac, infection). The remaining ~36% are flagged as indeterminate for clinician review. Even partial matching saves significant coordinator time.

## Package Structure

```
drosophila/
├── packages/
│   ├── drosophila_core/        # Pure Dart: models, parser, matching engine, services
│   └── drosophila_flutter/     # Flutter: SMART on FHIR app UI
└── examples/
    └── web_demo/               # Web demo with 3 sample oncology patients
```

Two packages following the katydid pattern — headless core (no Flutter dependency) for testability and potential CLI/server use, plus a Flutter UI package.

## drosophila_core

### Models

| Class | Purpose |
|-------|---------|
| `TrialModel` | Parsed clinical trial with structured eligibility criteria |
| `StructuredCriterion` | Single parsed criterion: category, structured value, confidence |
| `StructuredValue` | Sealed class with 9 subtypes (see below) |
| `PatientProfile` | mCODE-aligned patient snapshot from FHIR resources |
| `TrialMatchResult` | Per-trial result with score, verdict, criterion breakdown |
| `CriterionCategory` | 13-value enum for criterion classification |

#### StructuredValue subtypes

| Type | Example criterion |
|------|-------------------|
| `AgeRange` | "Age ≥18 years", "18-75 years of age" |
| `LabRequirement` | "ANC ≥1500/μL", "AST ≤2.5 x ULN" |
| `EcogRequirement` | "ECOG performance status 0-2" |
| `StagingRequirement` | "Stage III or IV", "metastatic disease" |
| `BiomarkerRequirement` | "HER2 positive", "PD-L1 TPS ≥1%" |
| `TherapyRequirement` | "≥2 prior lines of therapy" |
| `DiagnosisRequirement` | Coded diagnosis with ICD/SNOMED |
| `OrganFunctionRequirement` | "LVEF ≥50%", "QTc ≤470 ms" |
| `UnstructuredCriterion` | Anything that couldn't be parsed |

### Parser Pipeline

The parser takes raw criterion text from FHIR Group resources and produces structured criteria:

1. **Classify** (`CriterionClassifier`) — regex-based categorization into 13 categories. Order matters: pregnancy before demographics (to avoid "women" false-positive), biomarkers before staging.

2. **Extract** (8 category-specific extractors) — pull structured values from free text:
   - `AgeExtractor` — handles ranges, comparators, "at least N" phrasing
   - `LabExtractor` — maps ~57 lab name variants to LOINC codes, parses comparator + value + unit, handles ULN/LLN
   - `EcogExtractor` — ECOG scores, ranges, "0 or 1" patterns, Karnofsky conversion
   - `StagingExtractor` — AJCC stages (roman/arabic), ranges, "metastatic"/"locally advanced"
   - `BiomarkerExtractor` — 28 biomarker name variants, status (positive/negative/amplified), percentage thresholds
   - `PriorTherapyExtractor` — line counts, specific drug/regimen names, timing
   - `CardiacExtractor` — LVEF percentage, QTc interval
   - `InfectionExtractor` — HIV, HBV, HCV, TB mentions

### Mapping Tables

| File | Contents |
|------|----------|
| `loinc_mappings.dart` | 57 lab name variants → LOINC codes with display names and standard units |
| `biomarker_mappings.dart` | 28 biomarker name variants → LOINC/HGNC codes |
| `staging_mappings.dart` | AJCC stage text normalization, stage ordering, SNOMED/mCODE codes |
| `ecog_mappings.dart` | ECOG/Karnofsky LOINC codes, mCODE profile URLs, conversion table |

### Matching Engine

The `MatchingEngine` evaluates each criterion against a `PatientProfile`:

- **7 matchers** (demographic, lab, staging, biomarker, ECOG, therapy, generic)
- Each returns a `CriterionMatchResult` with verdict (`met`/`notMet`/`indeterminate`), patient value, and human-readable reason
- Exclusion criteria are handled by inverting the match
- Consent criteria are auto-skipped

**Scoring** (`TrialScorer`):
- Score: `(met + indeterminate × 0.3) / total` → 0.0 to 1.0
- Any failed exclusion criterion → score = 0
- Trials ranked by score descending

### Services

| Service | Purpose |
|---------|---------|
| `TrialIngestService` | Fetches trials from ClinicalTrials.gov API v2 (`?format=fhir.json`), parses FHIR Bundles (ResearchStudy + Group) into TrialModels |
| `PatientExtractService` | Pulls Patient, Condition, Observation, MedicationRequest, Procedure via FHIR REST in parallel, builds PatientProfile |
| `TrialStoreService` | In-memory cache of parsed trials keyed by NCT ID |
| `MatchingSession` | Top-level orchestrator coordinating ingest, caching, and matching |

## Usage

```dart
import 'package:drosophila_core/drosophila_core.dart';

// Create a session
final session = MatchingSession.create();

// Search for trials
final trials = await session.searchTrials(
  condition: 'breast cancer',
  pageSize: 20,
);

// Build a patient profile (from FHIR server or manually)
final patient = PatientProfile(
  patientId: 'patient-123',
  age: 52,
  sex: PatientSex.female,
  staging: [StagingInfo(stage: 'Stage IIIA')],
  biomarkers: [
    BiomarkerResult(name: 'HER2', status: 'positive'),
    BiomarkerResult(name: 'Estrogen Receptor', status: 'positive'),
  ],
  performanceStatus: PerformanceStatus(score: 1),
  labResults: [
    LabResult(name: 'ANC', loincCode: '751-8', value: 2500, unit: 'cells/uL'),
    LabResult(name: 'Hemoglobin', loincCode: '718-7', value: 11.2, unit: 'g/dL'),
  ],
);

// Match and rank
final results = session.matchPatient(patient);
for (final result in results) {
  print('${result.trial.nctId}: ${result.verdict.name} '
      '(score: ${result.score.toStringAsFixed(2)})');
  print('  Met: ${result.metCount}, Not met: ${result.notMetCount}, '
      'Indeterminate: ${result.indeterminateCount}');
}
```

## Development

```bash
# Install dependencies
cd packages/drosophila_core && dart pub get

# Run tests (46 passing)
dart test

# Analyze
dart analyze
```

### Test Coverage

| Test file | What it tests |
|-----------|---------------|
| `classifier_test.dart` | Classification of criteria into all 13 categories |
| `extractor_test.dart` | Age, ECOG, lab, staging, biomarker value extraction |
| `criteria_parser_test.dart` | End-to-end classify → extract pipeline |
| `matching_engine_test.dart` | Matching verdicts, exclusion handling, scoring, ranking |

## Implementation Status

| Phase | Status | Description |
|-------|--------|-------------|
| 1. Scaffolding | Done | Melos monorepo, package skeletons |
| 2. Models + Mappings | Done | All domain models, 4 mapping tables |
| 3. Criteria Parser | Done | Classifier, 8 extractors, orchestrator |
| 4. Trial Ingest | Done | ClinicalTrials.gov FHIR API client, caching |
| 5. Patient Extract + Matching | Done | FHIR patient queries, 7 matchers, scoring |
| 6. Flutter UI | Not started | SMART on FHIR launch, search/results/detail screens |

## Dependencies

- `fhir_r4` — FHIR R4 resource types and primitives
- `fhir_r4_at_rest` — FHIR REST client
- `fhir_r4_path` — FHIRPath query language
- `http` — HTTP client for ClinicalTrials.gov API
- `collection` — Collection utilities
- `meta` — `@immutable` annotations
