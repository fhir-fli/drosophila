# Drosophila — Feature Specification

## Vision

Drosophila surfaces relevant, actively recruiting clinical trials to oncology clinicians at the point of care, integrated into Epic via CDS Hooks and SMART on FHIR. It matches structured patient data (diagnosis, staging, biomarkers, labs, performance status, prior therapy) against parsed eligibility criteria from ClinicalTrials.gov, providing transparent reasoning for each match verdict.

---

## Current Features (Shipped)

### F1: Trial Ingestion from ClinicalTrials.gov

**Given** a cancer condition search term (e.g., "breast cancer")
**When** the engine queries ClinicalTrials.gov API v2
**Then** it returns parsed TrialModels with structured eligibility criteria

- Uses `format=json` (not FHIR format — FHIR only works per-study)
- Defaults to actively recruiting trials (`RECRUITING|ENROLLING_BY_INVITATION|NOT_YET_RECRUITING`)
- Parses free-text eligibility criteria into inclusion/exclusion sections
- Extracts individual criteria from bullet points and numbered lists

### F2: Criteria Classification & Extraction

**Given** a raw criterion string (e.g., "Age ≥18 years", "HER2 positive")
**When** the parser processes it
**Then** it produces a `StructuredCriterion` with category, structured value, and confidence score

13 categories: performanceStatus, pregnancy, demographics, labs, biomarkers, staging, priorTherapy, cardiac, infection, cns, consent, comorbidities, other

8 extractors:
- Age: ranges, comparators, "at least N"
- Lab: 57 name variants → LOINC, comparators, ULN/LLN
- ECOG: scores, ranges, Karnofsky conversion
- Staging: AJCC stages (roman/arabic), ranges, "metastatic"
- Biomarker: 28 variants, status, percentage thresholds
- Prior therapy: line counts, drug names, timing
- Cardiac: LVEF%, QTc interval
- Infection: HIV, HBV, HCV, TB

### F3: Patient Data Extraction from FHIR

**Given** a patient ID and FHIR server URL
**When** the extract service runs
**Then** it builds an mCODE-aligned PatientProfile

Resources fetched in parallel:
- Patient → age, sex
- Condition → cancer diagnosis (ICD-10 C00-C96, D00-D48; ~200 SNOMED codes), comorbidities
- Observation → labs, staging (TNM LOINC codes), biomarkers (16 LOINC codes), performance status
- MedicationRequest → medications + estimated prior lines of therapy
- Procedure → procedures

### F4: Matching Engine & Scoring

**Given** a PatientProfile and list of TrialModels
**When** the matching engine runs
**Then** each trial gets a TrialMatchResult with per-criterion verdicts, score, and overall verdict

- 7 matchers: demographic, lab, staging, biomarker, ECOG, therapy, generic
- Three verdicts: met, notMet, indeterminate
- Line-of-therapy matching: compares patient's `priorLinesOfTherapy` against trial requirements
- Specific therapy matching: medication/procedure names against required/excluded therapies
- Score = (met + indeterminate × 0.3) / total; exclusion failure → 0
- Trials ranked descending by score

### F5: Flutter UI

**Given** match results
**When** displayed in the app
**Then** the clinician sees a ranked list with score rings, verdict badges, and filter chips

- TrialListScreen: filter by All / Likely Eligible / Needs Review
- TrialDetailScreen: per-criterion breakdown with patient value, reason, verdict
- NotMet trials hidden by default
- ScoreRing, VerdictBadge, VerdictCounts, CriterionRow widgets

### F6: CDS Hooks Integration

**Given** a `patient-view` hook firing in the EHR
**When** the CDS service processes it
**Then** it returns a card with top trial matches and a SMART App Link

### F7: SMART on FHIR Launch

**Given** an EHR launch with `?iss=...&launch=...`
**When** the app performs OAuth
**Then** it authenticates and loads real patient data for matching

---

## Planned Features

### F8: Recruitment Status Display

**Priority:** High
**Status:** Not started

**Given** a trial match result
**When** displayed in the UI
**Then** the recruitment status (Recruiting, Not Yet Recruiting, etc.) is visible on the trial card

**Acceptance criteria:**
- Trial status shown as a colored badge on TrialCard
- Recruiting = green, Not Yet Recruiting = blue, Enrolling By Invitation = amber

### F9: Institutional Trial Cross-Reference

**Priority:** High (blocked — waiting for SharePoint access)
**Status:** Design phase

**Given** a list of trials from ClinicalTrials.gov
**When** the institution provides a list of internally open trials (NCT IDs from SharePoint/Excel)
**Then** trials that are also open internally are flagged as "Open at [Institution]"

**Acceptance criteria:**
- Support loading institutional trial list from CSV/Excel
- Match by NCT ID
- Display "Open Internally" badge on matching trials
- Sort internally-open trials higher
- Handle stale institutional data gracefully (show "last updated" date)

### F10: Enhanced Prior Therapy Matching

**Priority:** Medium
**Status:** Partially implemented (line count + specific drugs done; regimen grouping not done)

**Given** a patient with detailed treatment history
**When** matching against therapy-related criteria
**Then** the engine considers line of therapy, specific drugs, regimen grouping, and timing

**Acceptance criteria:**
- Concurrent medications grouped into single treatment lines (not counted separately)
- Washout period checking (e.g., "≥30 days since last chemotherapy")
- Regimen recognition (e.g., AC-T = doxorubicin + cyclophosphamide → taxane = 2 lines)

### F11: Location-Aware Filtering

**Priority:** Medium
**Status:** Not started

**Given** a patient's location or institution
**When** searching for trials
**Then** trials with sites near the patient are prioritized

**Acceptance criteria:**
- Use trial location data from ClinicalTrials.gov
- Filter or boost trials with sites within configurable radius
- Show distance/location on trial card

### F12: Saved Searches & Monitoring

**Priority:** Low
**Status:** Not started

**Given** a clinician saves a patient-trial search
**When** new trials are posted on ClinicalTrials.gov
**Then** the clinician is notified of new potential matches

---

## Non-Functional Requirements

- **Performance:** Trial search + matching should complete within 5 seconds for 20 trials
- **Accuracy:** All machine-matchable criteria must produce correct verdicts (no false met/notMet)
- **Transparency:** Every verdict must have a human-readable reason explaining the logic
- **Privacy:** No patient data leaves the session; all matching happens client-side
- **Accessibility:** All UI elements must have semantic labels for screen readers
