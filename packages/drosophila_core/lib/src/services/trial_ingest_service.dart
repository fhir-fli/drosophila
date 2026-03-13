import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:drosophila_core/src/models/criterion.dart';
import 'package:drosophila_core/src/models/trial_model.dart';
import 'package:drosophila_core/src/parser/criteria_parser.dart';

/// Fetches clinical trials from ClinicalTrials.gov API v2.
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

  /// Fetch trials matching a condition query.
  ///
  /// Returns parsed [TrialModel]s with structured eligibility criteria.
  Future<List<TrialModel>> fetchTrials({
    required String condition,
    String? location,
    int pageSize = 10,
    String? status,
  }) async {
    final queryParams = <String, String>{
      'format': 'json',
      'query.cond': condition,
      'pageSize': pageSize.toString(),
    };

    if (location != null) queryParams['query.locn'] = location;
    if (status != null) queryParams['filter.overallStatus'] = status;

    final uri = Uri.parse(_baseUrl).replace(queryParameters: queryParams);
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw TrialIngestException(
        'Failed to fetch trials: '
        '${response.statusCode} ${response.reasonPhrase}',
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final studies = json['studies'] as List<dynamic>? ?? [];

    return studies
        .map((s) => _parseStudy(s as Map<String, dynamic>))
        .whereType<TrialModel>()
        .toList();
  }

  TrialModel? _parseStudy(Map<String, dynamic> study) {
    final protocol =
        study['protocolSection'] as Map<String, dynamic>? ?? {};

    // Identification
    final idModule =
        protocol['identificationModule'] as Map<String, dynamic>? ?? {};
    final nctId = idModule['nctId'] as String?;
    if (nctId == null) return null;

    final title = (idModule['briefTitle'] as String?) ??
        (idModule['officialTitle'] as String?) ??
        'Untitled Study';

    // Status
    final statusModule =
        protocol['statusModule'] as Map<String, dynamic>? ?? {};
    final overallStatus = statusModule['overallStatus'] as String?;

    // Description
    final descModule =
        protocol['descriptionModule'] as Map<String, dynamic>? ?? {};
    final description = descModule['briefSummary'] as String?;

    // Design (phase, enrollment)
    final designModule =
        protocol['designModule'] as Map<String, dynamic>? ?? {};
    final phases = designModule['phases'] as List<dynamic>?;
    final phase = phases?.isNotEmpty == true
        ? _formatPhase(phases!.first as String)
        : null;
    final enrollmentInfo =
        designModule['enrollmentInfo'] as Map<String, dynamic>?;
    final enrollmentCount = enrollmentInfo?['count'] as int?;

    // Conditions
    final conditionsModule =
        protocol['conditionsModule'] as Map<String, dynamic>? ?? {};
    final conditions = (conditionsModule['conditions'] as List<dynamic>?)
            ?.cast<String>() ??
        [];

    // Sponsor
    final sponsorModule =
        protocol['sponsorCollaboratorsModule'] as Map<String, dynamic>? ??
            {};
    final leadSponsor =
        sponsorModule['leadSponsor'] as Map<String, dynamic>?;
    final sponsor = leadSponsor?['name'] as String?;

    // Locations
    final contactsModule =
        protocol['contactsLocationsModule'] as Map<String, dynamic>? ??
            {};
    final locationsList =
        contactsModule['locations'] as List<dynamic>? ?? [];
    final locations = locationsList
        .cast<Map<String, dynamic>>()
        .map(
          (loc) => TrialLocation(
            facility: loc['facility'] as String?,
            city: loc['city'] as String?,
            state: loc['state'] as String?,
            country: loc['country'] as String?,
          ),
        )
        .toList();

    // Interventions
    final armsModule =
        protocol['armsInterventionsModule'] as Map<String, dynamic>? ??
            {};
    final interventionsList =
        armsModule['interventions'] as List<dynamic>? ?? [];
    final interventions = interventionsList
        .cast<Map<String, dynamic>>()
        .map((i) => i['name'] as String? ?? '')
        .where((n) => n.isNotEmpty)
        .toList();

    // Eligibility criteria — parse free text into structured criteria
    final eligModule =
        protocol['eligibilityModule'] as Map<String, dynamic>? ?? {};
    final criteriaText =
        eligModule['eligibilityCriteria'] as String? ?? '';

    final rawCriteria = _parseCriteriaText(criteriaText);
    final parsed = _parser.parseAll(rawCriteria);

    return TrialModel(
      nctId: nctId,
      title: title,
      status: _formatStatus(overallStatus),
      phase: phase,
      description: description,
      conditions: conditions,
      interventions: interventions,
      sponsor: sponsor,
      enrollmentCount: enrollmentCount,
      locations: locations,
      inclusionCriteria: parsed.where((c) => !c.isExclusion).toList(),
      exclusionCriteria: parsed.where((c) => c.isExclusion).toList(),
      lastUpdated: DateTime.now(),
    );
  }

  /// Parse eligibility criteria free text into individual criteria.
  ///
  /// The text typically follows the pattern:
  /// ```
  /// Inclusion Criteria:
  /// * criterion 1
  /// * criterion 2
  ///
  /// Exclusion Criteria:
  /// * criterion 1
  /// ```
  List<RawCriterion> _parseCriteriaText(String text) {
    if (text.trim().isEmpty) return [];

    final criteria = <RawCriterion>[];
    var isExclusion = false;

    // Split into lines and process
    final lines = text.split('\n');
    final buffer = StringBuffer();

    for (final rawLine in lines) {
      final line = rawLine.trim();

      // Detect section headers
      if (RegExp(r'^inclusion\s+criteria', caseSensitive: false)
          .hasMatch(line)) {
        _flushBuffer(buffer, criteria, isExclusion: isExclusion);
        isExclusion = false;
        continue;
      }
      if (RegExp(r'^exclusion\s+criteria', caseSensitive: false)
          .hasMatch(line)) {
        _flushBuffer(buffer, criteria, isExclusion: isExclusion);
        isExclusion = true;
        continue;
      }

      // Skip empty lines and section markers
      if (line.isEmpty || line == ':' || line == '*') {
        _flushBuffer(buffer, criteria, isExclusion: isExclusion);
        continue;
      }

      // Check if this is a new bullet point
      final bulletMatch =
          RegExp(r'^[\*\-\d]+[\.\)]*\s*(.*)').firstMatch(line);
      if (bulletMatch != null) {
        _flushBuffer(buffer, criteria, isExclusion: isExclusion);
        final content = bulletMatch.group(1)?.trim() ?? '';
        if (content.isNotEmpty) buffer.write(content);
      } else if (buffer.isNotEmpty) {
        // Continuation of previous criterion
        buffer
          ..write(' ')
          ..write(line);
      } else {
        // Standalone line (no bullet)
        buffer.write(line);
      }
    }

    // Flush remaining
    _flushBuffer(buffer, criteria, isExclusion: isExclusion);

    return criteria;
  }

  void _flushBuffer(
    StringBuffer buffer,
    List<RawCriterion> criteria, {
    required bool isExclusion,
  }) {
    if (buffer.isEmpty) return;
    final text = buffer.toString().trim();
    if (text.isNotEmpty) {
      criteria.add(RawCriterion(text: text, isExclusion: isExclusion));
    }
    buffer.clear();
  }

  String? _formatPhase(String raw) {
    // API returns e.g. "PHASE1", "PHASE2", "PHASE3", "NA"
    final match = RegExp(r'PHASE(\d)').firstMatch(raw);
    if (match != null) return 'Phase ${match.group(1)}';
    if (raw == 'EARLY_PHASE1') return 'Early Phase 1';
    return null;
  }

  String? _formatStatus(String? raw) {
    if (raw == null) return null;
    // Convert "RECRUITING" -> "Recruiting", etc.
    return raw
        .replaceAll('_', ' ')
        .toLowerCase()
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}

/// Exception thrown when trial ingestion fails.
class TrialIngestException implements Exception {
  TrialIngestException(this.message);
  final String message;

  @override
  String toString() => 'TrialIngestException: $message';
}
