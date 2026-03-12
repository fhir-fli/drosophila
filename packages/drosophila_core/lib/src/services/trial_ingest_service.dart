import 'dart:convert';

import 'package:fhir_r4/fhir_r4.dart';
import 'package:http/http.dart' as http;

import 'package:drosophila_core/src/models/criterion.dart';
import 'package:drosophila_core/src/models/trial_model.dart';
import 'package:drosophila_core/src/parser/criteria_parser.dart';

/// Fetches clinical trials from ClinicalTrials.gov API v2 in FHIR format.
class TrialIngestService {
  /// Creates a [TrialIngestService].
  TrialIngestService({
    http.Client? httpClient,
    CriteriaParser? parser,
  })  : _client = httpClient ?? http.Client(),
        _parser = parser ?? CriteriaParser();

  final http.Client _client;
  final CriteriaParser _parser;

  static const String _baseUrl =
      'https://clinicaltrials.gov/api/v2/studies';

  /// Fetch trials matching a condition query in FHIR format.
  ///
  /// Returns parsed [TrialModel]s with structured eligibility criteria.
  Future<List<TrialModel>> fetchTrials({
    required String condition,
    String? location,
    int pageSize = 10,
    String? status,
  }) async {
    final queryParams = <String, String>{
      'format': 'fhir.json',
      'query.cond': condition,
      'pageSize': pageSize.toString(),
    };

    if (location != null) queryParams['query.locn'] = location;
    if (status != null) queryParams['filter.overallStatus'] = status;

    final uri = Uri.parse(_baseUrl).replace(queryParameters: queryParams);
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw TrialIngestException(
        'Failed to fetch trials: ${response.statusCode} ${response.reasonPhrase}',
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final bundle = Bundle.fromJson(json);

    return _parseFhirBundle(bundle);
  }

  /// Parse a FHIR Bundle into TrialModels.
  List<TrialModel> _parseFhirBundle(Bundle bundle) {
    final trials = <TrialModel>[];
    final entries = bundle.entry ?? [];

    // Collect resources by type
    final studies = <ResearchStudy>[];
    final groups = <String, FhirGroup>{};

    for (final entry in entries) {
      final resource = entry.resource;
      if (resource is ResearchStudy) {
        studies.add(resource);
      } else if (resource is FhirGroup) {
        final id = resource.id?.valueString;
        if (id != null) groups[id] = resource;
      }
    }

    for (final study in studies) {
      final trial = _parseResearchStudy(study, groups);
      if (trial != null) trials.add(trial);
    }

    return trials;
  }

  TrialModel? _parseResearchStudy(
    ResearchStudy study,
    Map<String, FhirGroup> groups,
  ) {
    final nctId = _extractNctId(study);
    if (nctId == null) return null;

    final title = study.title?.valueString ?? 'Untitled Study';

    // Extract enrollment/eligibility group
    final rawCriteria = <RawCriterion>[];
    for (final ref in study.enrollment ?? <Reference>[]) {
      final refStr = ref.reference?.valueString;
      if (refStr == null) continue;
      final groupId = refStr.replaceFirst('#', '').replaceFirst('Group/', '');
      final group = groups[groupId];
      if (group != null) {
        rawCriteria.addAll(_extractCriteriaFromGroup(group));
      }
    }

    final parsed = _parser.parseAll(rawCriteria);

    return TrialModel(
      nctId: nctId,
      title: title,
      status: study.status.valueString,
      phase: _extractPhase(study),
      conditions: _extractConditions(study),
      interventions: _extractInterventions(study),
      sponsor: _extractSponsor(study),
      locations: _extractLocations(study),
      inclusionCriteria: parsed.where((c) => !c.isExclusion).toList(),
      exclusionCriteria: parsed.where((c) => c.isExclusion).toList(),
      lastUpdated: DateTime.now(),
    );
  }

  String? _extractNctId(ResearchStudy study) {
    for (final identifier in study.identifier ?? <Identifier>[]) {
      final value = identifier.value?.valueString;
      if (value != null && value.startsWith('NCT')) return value;
    }
    return study.id?.valueString;
  }

  String? _extractPhase(ResearchStudy study) {
    return study.phase?.coding?.firstOrNull?.display?.valueString ??
        study.phase?.text?.valueString;
  }

  List<String> _extractConditions(ResearchStudy study) {
    return (study.condition ?? <CodeableConcept>[])
        .map((c) => c.text?.valueString ?? c.coding?.firstOrNull?.display?.valueString)
        .whereType<String>()
        .toList();
  }

  List<String> _extractInterventions(ResearchStudy study) {
    // ResearchStudy doesn't have a direct interventions field in R4;
    // this would come from the protocol or contained resources
    return [];
  }

  String? _extractSponsor(ResearchStudy study) {
    return study.sponsor?.display?.valueString;
  }

  List<TrialLocation> _extractLocations(ResearchStudy study) {
    return (study.site ?? <Reference>[])
        .map((ref) => TrialLocation(facility: ref.display?.valueString))
        .toList();
  }

  List<RawCriterion> _extractCriteriaFromGroup(FhirGroup group) {
    final criteria = <RawCriterion>[];

    for (final characteristic in group.characteristic ?? <GroupCharacteristic>[]) {
      final text = characteristic.valueCodeableConcept?.text?.valueString ??
          characteristic.valueCodeableConcept?.coding?.firstOrNull?.display?.valueString;

      if (text == null || text.trim().isEmpty) continue;

      criteria.add(RawCriterion(
        text: text,
        isExclusion: characteristic.exclude.valueBoolean ?? false,
      ));
    }

    return criteria;
  }
}

/// Exception thrown when trial ingestion fails.
class TrialIngestException implements Exception {
  TrialIngestException(this.message);
  final String message;

  @override
  String toString() => 'TrialIngestException: $message';
}
