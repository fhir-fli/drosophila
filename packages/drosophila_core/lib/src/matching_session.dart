import 'package:drosophila_core/src/engine/matching_engine.dart';
import 'package:drosophila_core/src/models/match_result.dart';
import 'package:drosophila_core/src/models/patient_profile.dart';
import 'package:drosophila_core/src/models/trial_model.dart';
import 'package:drosophila_core/src/services/trial_ingest_service.dart';
import 'package:drosophila_core/src/services/trial_store_service.dart';

/// Top-level orchestrator for clinical trial matching.
///
/// Coordinates trial fetching, patient data extraction, and matching.
class MatchingSession {
  MatchingSession._({
    required TrialIngestService ingestService,
    required TrialStoreService storeService,
    required MatchingEngine engine,
  })  : _ingestService = ingestService,
        _storeService = storeService,
        _engine = engine;

  /// Create a new matching session.
  factory MatchingSession.create({
    TrialIngestService? ingestService,
    TrialStoreService? storeService,
    MatchingEngine? engine,
  }) {
    return MatchingSession._(
      ingestService: ingestService ?? TrialIngestService(),
      storeService: storeService ?? TrialStoreService(),
      engine: engine ?? MatchingEngine(),
    );
  }

  final TrialIngestService _ingestService;
  final TrialStoreService _storeService;
  final MatchingEngine _engine;

  /// Default recruitment statuses to fetch.
  ///
  /// ClinicalTrials.gov supports pipe-delimited status values.
  /// We default to actively open trials only.
  static const String activeRecruitmentStatuses =
      'RECRUITING|ENROLLING_BY_INVITATION|NOT_YET_RECRUITING';

  /// Search for trials and cache results.
  ///
  /// By default, only trials that are actively recruiting (or not yet
  /// recruiting) are returned. Pass [status] to override — use `null`
  /// to fetch all statuses regardless of recruitment state.
  Future<List<TrialModel>> searchTrials({
    required String condition,
    String? location,
    int pageSize = 10,
    String? status = activeRecruitmentStatuses,
  }) async {
    final trials = await _ingestService.fetchTrials(
      condition: condition,
      location: location,
      pageSize: pageSize,
      status: status,
    );
    _storeService.storeAll(trials);
    return trials;
  }

  /// Match a patient against all cached trials.
  List<TrialMatchResult> matchPatient(PatientProfile patient) {
    final trials = _storeService.getAll();
    return _engine.matchAll(trials, patient);
  }

  /// Match a patient against specific trials.
  List<TrialMatchResult> matchPatientAgainst(
    PatientProfile patient,
    List<TrialModel> trials,
  ) {
    return _engine.matchAll(trials, patient);
  }

  /// Get cached trials.
  List<TrialModel> get cachedTrials => _storeService.getAll();

  /// Clear trial cache.
  void clearCache() => _storeService.clear();
}
