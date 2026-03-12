/// Clinical trial matching engine for cancer patients.
///
/// Drosophila is a FHIR-native clinical trial matcher that parses
/// eligibility criteria from ClinicalTrials.gov, extracts patient data
/// via FHIR APIs, and surfaces ranked trial matches.
library drosophila_core;

// Models
export 'src/models/criterion.dart';
export 'src/models/criterion_category.dart';
export 'src/models/match_result.dart';
export 'src/models/patient_profile.dart';
export 'src/models/structured_value.dart';
export 'src/models/trial_model.dart';

// Mappings
export 'src/mappings/biomarker_mappings.dart';
export 'src/mappings/ecog_mappings.dart';
export 'src/mappings/loinc_mappings.dart';
export 'src/mappings/staging_mappings.dart';

// Parser
export 'src/parser/classifier.dart';
export 'src/parser/criteria_parser.dart';
export 'src/parser/text_patterns.dart';

// Engine
export 'src/engine/matching_engine.dart';
export 'src/engine/scoring.dart';

// Services
export 'src/services/patient_extract_service.dart';
export 'src/services/trial_ingest_service.dart';
export 'src/services/trial_store_service.dart';

// Orchestrator
export 'src/matching_session.dart';
