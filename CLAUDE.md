# CLAUDE.md

# 🛑🛑🛑 ABSOLUTE RULE #1 — INCREMENTAL OUTPUT — NO EXCEPTIONS — READ THIS FIRST 🛑🛑🛑

## **EVERY SCRIPT WRITES RESULTS TO DISK INCREMENTALLY. EVERY ITERATION. NO EXCEPTIONS. NEVER.**

Violated multiple times; **the user has been furious every single time**. Applies to EVERY script — regardless of runtime, regardless of how "throwaway" it feels. No exceptions.

**If you think "this is just a quick diagnostic, I don't need to write incrementally" — THAT THOUGHT IS THE VIOLATION.** Stop. Open the file. Write incrementally. NOW.

**MANDATORY pattern:**
```python
fh = open(out_path, 'w'); fh.write('header\n')
for item in items:
    result = compute(item)
    fh.write(f'{result}\n'); fh.flush()
    print(f'{item}: {result}', flush=True)
fh.close()
```

**FORBIDDEN:** `results.append(...)` accumulators with a final `json.dumps`; `print()` without `flush=True`; bash pipes that buffer (`| head`, `| tail`, `| tee`, `| grep`); single `>` redirect with no incremental writes; `concurrent.futures` final-collection patterns; importing/running ANY existing script WITHOUT first opening it to check for buffering.

**Before running any existing script: READ IT.** If it buffers, fix it first. No exceptions.

The user has been burned by scripts that ran 11+ minutes, crashed at the end, and left zero output. **Buffered output is data loss waiting to happen.** Apply every time.

---

This file provides guidance to Claude Code when working with the drosophila repository.

## Repository Overview

Drosophila is a clinical trial matching engine for oncology patients. It's a FHIR-native SMART on FHIR app that integrates with EHRs (Epic), pulls structured patient data via FHIR APIs, compares it against parsed eligibility criteria from ClinicalTrials.gov, and surfaces ranked trial matches at the point of care.

Two-stage EHR integration: CDS Hooks `patient-view` hook returns a summary card; clinician clicks SMART App Link to launch the full app inside the EHR.

## Key Documents

- **SPEC.md** — Feature specifications with current and planned features. Source of truth for what to build.
- **PLAN.md** — Ordered task breakdown with checkboxes. Update after completing each step.
- **DEVELOPMENT.md** — Development methodology (TDD, spec-driven, context management).

## Development Workflow (TDD)

All features are built test-first:
1. Read the relevant feature spec in SPEC.md
2. Write failing tests (red) — tests are specs, be descriptive
3. Implement minimal code to pass tests (green)
4. Refactor if needed (keep tests green)
5. Commit on green
6. Update PLAN.md

**IMPORTANT: Do not skip the test-writing step.** Write tests before or alongside implementation, never after.

## Package Structure

```
drosophila/
├── packages/
│   ├── drosophila_core/        # Pure Dart — no Flutter dependency
│   │   ├── lib/src/
│   │   │   ├── models/          # TrialModel, PatientProfile, MatchResult, Criterion
│   │   │   ├── services/        # TrialIngestService, PatientExtractService, TrialStoreService
│   │   │   ├── parser/          # CriteriaParser, classifier, extractors/
│   │   │   ├── engine/          # MatchingEngine, TrialScorer, matchers/
│   │   │   ├── mappings/        # LOINC, biomarker, staging, ECOG code tables
│   │   │   └── matching_session.dart  # Top-level orchestrator
│   │   └── test/
│   └── drosophila_flutter/     # Flutter UI
│       ├── lib/src/
│       │   ├── screens/         # TrialListScreen, TrialDetailScreen
│       │   ├── widgets/         # TrialCard, ScoreRing, VerdictBadge, CriterionRow
│       │   ├── services/        # SmartLaunchService, TrialMatchingCdsService
│       │   └── theme/           # DrosophilaColors, drosophilaTheme()
│       └── test/
└── examples/
    └── web_demo/               # Web demo with 3 sample oncology patients
```

## Commands

```bash
# Install dependencies (from repo root)
melos bootstrap

# Or for a single package
cd packages/drosophila_core && dart pub get

# Run all tests
cd packages/drosophila_core && dart test
cd packages/drosophila_flutter && flutter test

# Run a specific test file
dart test test/matching_engine_test.dart

# Analyze code
dart analyze packages/drosophila_core
dart analyze packages/drosophila_flutter

# Format code
dart format packages/drosophila_core
dart format packages/drosophila_flutter

# Build web demo
cd examples/web_demo && flutter build web --release --base-href="/fhir_fli_documentation/drosophila/"
```

## Architecture

### Core Pipeline

```
ClinicalTrials.gov API v2 ──► TrialIngestService ──► CriteriaParser ──► TrialModel
                                                     (classify → extract)     │
EHR FHIR Server ──► PatientExtractService ──► PatientProfile                 │
                                                    │                         │
                                                    └──► MatchingEngine ◄─────┘
                                                              │
                                                    Ranked TrialMatchResults
```

### Key Design Decisions

1. **ClinicalTrials.gov uses v2 JSON format** (`format=json`), NOT FHIR format. The FHIR format only works on single-study endpoints, not search.
2. **Default to recruiting trials only** — `searchTrials()` filters to `RECRUITING|ENROLLING_BY_INVITATION|NOT_YET_RECRUITING` by default.
3. **Three-state verdicts** — `met`, `notMet`, `indeterminate`. Indeterminate means data gap, not failure.
4. **Exclusion criteria zero the score** — any failed exclusion criterion → score = 0 immediately.
5. **Indeterminate weighted at 0.3** — partial credit for criteria we can't evaluate.
6. **PatientProfile is mCODE-aligned** — cancer condition, staging (AJCC), biomarkers (LOINC-coded), performance status (ECOG/Karnofsky), prior lines of therapy.

### Criterion Categories (13)

performanceStatus, pregnancy, demographics, labs, biomarkers, staging, priorTherapy, cardiac, infection, cns, consent, comorbidities, other

Classification order matters: more specific categories are checked first (e.g., pregnancy before demographics).

### FHIR R4 API Patterns

- Primitive values: use `.valueString` (not `.value`) on `FhirString`, `FhirCode`, `FhirDate`, etc.
- Enum types: factory constructors take `String?`, e.g., `AdministrativeGender('male')`
- Resource `id` field is `FhirString?` — use `FhirString(id)`
- Empty Bundle from server may have `entry: null` — always use `?? []`
- Polymorphic fields: `value[x]` → `valueString`, `valueBoolean`, etc. with `valueX` accessor

## Code Style

Uses `very_good_analysis` with overrides:
- `avoid_positional_boolean_parameters`: disabled
- `always_put_required_named_parameters_first`: disabled
- `document_ignores`: disabled
- `comment_references`: disabled
- `avoid_catches_without_on_clauses`: disabled

## Test Organization

- `test/classifier_test.dart` — Classification into 13 categories
- `test/extractor_test.dart` — Age, ECOG, lab, staging, biomarker extraction
- `test/criteria_parser_test.dart` — End-to-end classify → extract pipeline
- `test/matching_engine_test.dart` — Matching verdicts, therapy line matching, exclusion handling, scoring, ranking
- `test/patient_extract_test.dart` — ICD-10/SNOMED cancer detection, staging model, performance status

Tests must run fast — no real network calls. Use mock HTTP clients for API tests.

## Boundaries

**Always do:**
- Run tests before committing
- Write tests alongside new features
- Default to recruiting-only trial searches
- Provide human-readable `reason` strings on every match verdict

**Ask first:**
- Changing the scoring formula or verdict logic
- Adding new criterion categories
- Modifying the ClinicalTrials.gov API query structure
- Changes to PatientProfile that affect FHIR extraction

**Never do:**
- Skip tests for matching engine changes
- Hardcode patient data outside of test fixtures and sample_data.dart
- Make network calls in unit tests
- Commit API keys or patient data

## Parent Monorepo

This repo lives alongside other FHIR packages at `/home/grey/dev/fhir/`. See the parent `CLAUDE.md` at `/home/grey/dev/fhir/CLAUDE.md` for broader context on the FHIR package ecosystem.
