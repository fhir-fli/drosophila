# Drosophila — Implementation Plan

## Completed

- [x] Phase 1: Scaffolding — Melos monorepo, package skeletons
- [x] Phase 2: Models + Mappings — All domain models, 4 mapping tables
- [x] Phase 3: Criteria Parser — Classifier, 8 extractors, orchestrator
- [x] Phase 4: Trial Ingest — ClinicalTrials.gov API v2 client, caching
- [x] Phase 5: Patient Extract + Matching — FHIR patient queries, 7 matchers, scoring
- [x] Phase 6: Flutter UI — SMART on FHIR launch, search/results/detail screens, CDS Hooks
- [x] Phase 7: Web Demo — 3 sample oncology patients, deployed to docs site
- [x] Phase 8: Recruiting Filter + Line-of-Therapy — Default to recruiting-only, prior lines matching

## In Progress

### Phase 9: Recruitment Status Display (F8) -- DONE
- [x] Add recruitment status badge to TrialCard widget
- [x] Color-code by status (Recruiting=green, Not Yet=blue, Enrolling By Invitation=amber)
- [x] Add tests for status badge rendering

### Phase 10: Enhanced Prior Therapy (F10)
- [ ] Group concurrent medications into treatment lines (by overlapping dates)
- [ ] Add regimen recognition (common regimen patterns → single line)
- [ ] Add washout period checking
- [ ] Tests for regimen grouping and washout logic

## Upcoming

### Phase 11: Institutional Cross-Reference (F9) — BLOCKED
- [ ] Define institutional trial list format (CSV with NCT ID + status + last updated)
- [ ] Service to load and parse institutional trial list
- [ ] Cross-reference ClinicalTrials.gov results with institutional list
- [ ] "Open Internally" badge on matching trials
- [ ] Sort internally-open trials higher
- [ ] Tests for cross-reference logic
- **Blocked:** Waiting for SharePoint access to institutional trial spreadsheet

### Phase 12: Location-Aware Filtering (F11)
- [ ] Extract and store trial site locations from API response
- [ ] Distance calculation between patient location and trial sites
- [ ] Location filter/boost in search results
- [ ] Location display on trial cards

### Phase 13: Production Hardening
- [ ] Error handling for ClinicalTrials.gov API failures (rate limiting, timeouts)
- [ ] Retry logic with exponential backoff
- [ ] Caching strategy for repeated searches
- [ ] Analytics/logging for match quality tracking
- [ ] End-to-end tests against Epic sandbox
