import 'dart:convert';

import 'package:fhir_r4/fhir_r4.dart';
import 'package:fhir_r4_at_rest/fhir_r4_at_rest.dart';

import 'package:drosophila_core/src/models/patient_profile.dart';

/// Extracts patient data from a FHIR server and builds a [PatientProfile].
class PatientExtractService {
  /// Creates a [PatientExtractService].
  PatientExtractService({
    required this.fhirBaseUrl,
    this.headers = const {},
  });

  /// The FHIR server base URL.
  final String fhirBaseUrl;

  /// Authorization headers for FHIR requests.
  final Map<String, String> headers;

  /// Build a complete patient profile from the FHIR server.
  Future<PatientProfile> buildProfile(String patientId) async {
    final base = Uri.parse(fhirBaseUrl);

    // Fetch all resources in parallel
    final results = await Future.wait([
      _fetchPatient(base, patientId),
      _fetchConditions(base, patientId),
      _fetchObservations(base, patientId),
      _fetchMedicationRequests(base, patientId),
      _fetchProcedures(base, patientId),
    ]);

    final patient = results[0] as Patient?;
    final conditions = results[1] as List<Condition>;
    final observations = results[2] as List<Observation>;
    final medications = results[3] as List<MedicationRequest>;
    final procedures = results[4] as List<Procedure>;

    return _buildProfileFromResources(
      patientId: patientId,
      patient: patient,
      conditions: conditions,
      observations: observations,
      medications: medications,
      procedures: procedures,
    );
  }

  Future<Patient?> _fetchPatient(Uri base, String patientId) async {
    try {
      final request = FhirReadRequest(
        base: base,
        resourceType: 'Patient',
        id: patientId,
        headers: headers,
      );
      final response = await request.sendRequest();
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final resource = Resource.fromJson(json);
        if (resource is Patient) return resource;
      }
    } catch (_) {
      // Return null if patient not found
    }
    return null;
  }

  Future<List<Condition>> _fetchConditions(Uri base, String patientId) async {
    try {
      final request = FhirSearchRequest(
        base: base,
        resourceType: 'Condition',
        parameters: RestfulParameters()..add('patient', patientId),
        headers: headers,
      );
      final response = await request.sendRequest();
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final resource = Resource.fromJson(json);
        if (resource is Bundle) {
          return (resource.entry ?? [])
              .map((e) => e.resource)
              .whereType<Condition>()
              .toList();
        }
      }
    } catch (_) {
      // Return empty on error
    }
    return [];
  }

  Future<List<Observation>> _fetchObservations(
    Uri base,
    String patientId,
  ) async {
    try {
      final request = FhirSearchRequest(
        base: base,
        resourceType: 'Observation',
        parameters: RestfulParameters()
          ..add('patient', patientId)
          ..add('category', 'laboratory,vital-signs'),
        headers: headers,
      );
      final response = await request.sendRequest();
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final resource = Resource.fromJson(json);
        if (resource is Bundle) {
          return (resource.entry ?? [])
              .map((e) => e.resource)
              .whereType<Observation>()
              .toList();
        }
      }
    } catch (_) {
      // Return empty on error
    }
    return [];
  }

  Future<List<MedicationRequest>> _fetchMedicationRequests(
    Uri base,
    String patientId,
  ) async {
    try {
      final request = FhirSearchRequest(
        base: base,
        resourceType: 'MedicationRequest',
        parameters: RestfulParameters()..add('patient', patientId),
        headers: headers,
      );
      final response = await request.sendRequest();
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final resource = Resource.fromJson(json);
        if (resource is Bundle) {
          return (resource.entry ?? [])
              .map((e) => e.resource)
              .whereType<MedicationRequest>()
              .toList();
        }
      }
    } catch (_) {
      // Return empty on error
    }
    return [];
  }

  Future<List<Procedure>> _fetchProcedures(
    Uri base,
    String patientId,
  ) async {
    try {
      final request = FhirSearchRequest(
        base: base,
        resourceType: 'Procedure',
        parameters: RestfulParameters()..add('patient', patientId),
        headers: headers,
      );
      final response = await request.sendRequest();
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final resource = Resource.fromJson(json);
        if (resource is Bundle) {
          return (resource.entry ?? [])
              .map((e) => e.resource)
              .whereType<Procedure>()
              .toList();
        }
      }
    } catch (_) {
      // Return empty on error
    }
    return [];
  }

  PatientProfile _buildProfileFromResources({
    required String patientId,
    Patient? patient,
    required List<Condition> conditions,
    required List<Observation> observations,
    required List<MedicationRequest> medications,
    required List<Procedure> procedures,
  }) {
    return PatientProfile(
      patientId: patientId,
      age: _extractAge(patient),
      sex: _extractSex(patient),
      primaryCancerCondition: _extractCancerCondition(conditions),
      staging: _extractStaging(observations),
      biomarkers: _extractBiomarkers(observations),
      labResults: _extractLabs(observations),
      performanceStatus: _extractPerformanceStatus(observations),
      medications: _extractMedications(medications),
      procedures: _extractProcedures(procedures),
      comorbidities: _extractComorbidities(conditions),
    );
  }

  int? _extractAge(Patient? patient) {
    final birthDate = patient?.birthDate?.valueDateTime;
    if (birthDate == null) return null;
    final now = DateTime.now();
    var age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  PatientSex? _extractSex(Patient? patient) {
    final code = patient?.gender?.valueString;
    if (code == null) return null;
    return switch (code) {
      'male' => PatientSex.male,
      'female' => PatientSex.female,
      'other' => PatientSex.other,
      _ => PatientSex.unknown,
    };
  }

  CancerCondition? _extractCancerCondition(List<Condition> conditions) {
    // Look for conditions with cancer-related codes
    for (final condition in conditions) {
      final codings = condition.code?.coding ?? [];
      for (final coding in codings) {
        final code = coding.code?.valueString;
        final system = coding.system?.valueString;
        // Check for ICD-10 cancer codes (C00-C97) or SNOMED cancer codes
        if (system != null &&
            code != null &&
            (code.startsWith('C') || _isCancerSnomed(code))) {
          return CancerCondition(
            code: code,
            display: coding.display?.valueString ?? condition.code?.text?.valueString,
            bodySite: condition.bodySite?.firstOrNull?.text?.valueString,
          );
        }
      }
    }
    return null;
  }

  bool _isCancerSnomed(String code) {
    // Common SNOMED cancer codes start with 363 or 254
    return code.startsWith('363') || code.startsWith('254');
  }

  List<StagingInfo> _extractStaging(List<Observation> observations) {
    final staging = <StagingInfo>[];
    for (final obs in observations) {
      final codings = obs.code.coding ?? [];
      for (final coding in codings) {
        final code = coding.code?.valueString;
        if (code == '21908-9' || code == '21902-2') {
          // TNM stage group codes
          staging.add(StagingInfo(
            stage: obs.valueCodeableConcept?.text?.valueString ??
                obs.valueCodeableConcept?.coding?.firstOrNull?.display?.valueString,
            system: code == '21908-9' ? 'pathological' : 'clinical',
          ));
        }
      }
    }
    return staging;
  }

  List<BiomarkerResult> _extractBiomarkers(List<Observation> observations) {
    final biomarkers = <BiomarkerResult>[];
    const biomarkerCodes = {
      '85319-2': 'HER2',
      '85337-4': 'Estrogen Receptor',
      '85339-0': 'Progesterone Receptor',
      '85147-7': 'PD-L1',
      '81695-9': 'MSI',
      '94076-7': 'TMB',
    };

    for (final obs in observations) {
      final codings = obs.code.coding ?? [];
      for (final coding in codings) {
        final code = coding.code?.valueString;
        if (code != null && biomarkerCodes.containsKey(code)) {
          biomarkers.add(BiomarkerResult(
            name: biomarkerCodes[code]!,
            loincCode: code,
            status: obs.valueCodeableConcept?.text?.valueString ??
                obs.valueCodeableConcept?.coding?.firstOrNull?.display?.valueString,
            value: obs.valueQuantity?.value?.valueDouble,
            unit: obs.valueQuantity?.unit?.valueString,
          ));
        }
      }
    }
    return biomarkers;
  }

  List<LabResult> _extractLabs(List<Observation> observations) {
    final labs = <LabResult>[];
    for (final obs in observations) {
      final categories = obs.category ?? [];
      final isLab = categories.any((cat) => cat.coding?.any(
                (c) => c.code?.valueString == 'laboratory',
              ) ??
          false);

      if (!isLab) continue;

      final code =
          obs.code.coding?.firstOrNull?.code?.valueString ?? '';
      final display =
          obs.code.coding?.firstOrNull?.display?.valueString ??
              obs.code.text?.valueString ??
              'Unknown';

      labs.add(LabResult(
        name: display,
        loincCode: code,
        value: obs.valueQuantity?.value?.valueDouble,
        unit: obs.valueQuantity?.unit?.valueString,
        dateTime: obs.effectiveDateTime?.valueDateTime,
      ));
    }
    return labs;
  }

  PerformanceStatus? _extractPerformanceStatus(
    List<Observation> observations,
  ) {
    for (final obs in observations) {
      final codings = obs.code.coding ?? [];
      for (final coding in codings) {
        final code = coding.code?.valueString;
        if (code == '89247-1') {
          // ECOG
          final score = obs.valueInteger?.valueInt ??
              int.tryParse(
                obs.valueCodeableConcept?.coding?.firstOrNull?.code?.valueString ??
                    '',
              );
          if (score != null) {
            return PerformanceStatus(
              score: score,
              system: PerformanceStatusSystem.ecog,
            );
          }
        }
        if (code == '89243-0') {
          // Karnofsky
          final score = obs.valueInteger?.valueInt;
          if (score != null) {
            return PerformanceStatus(
              score: score,
              system: PerformanceStatusSystem.karnofsky,
            );
          }
        }
      }
    }
    return null;
  }

  List<MedicationInfo> _extractMedications(
    List<MedicationRequest> requests,
  ) {
    return requests.map((req) {
      final name = req.medicationCodeableConcept?.text?.valueString ??
          req.medicationCodeableConcept?.coding?.firstOrNull?.display?.valueString ??
          'Unknown medication';
      return MedicationInfo(
        name: name,
        code: req.medicationCodeableConcept?.coding?.firstOrNull?.code?.valueString,
        status: req.status.valueString,
      );
    }).toList();
  }

  List<ProcedureInfo> _extractProcedures(List<Procedure> procedures) {
    return procedures.map((proc) {
      return ProcedureInfo(
        name: proc.code?.text?.valueString ??
            proc.code?.coding?.firstOrNull?.display?.valueString ??
            'Unknown procedure',
        code: proc.code?.coding?.firstOrNull?.code?.valueString,
      );
    }).toList();
  }

  List<ComorbidityInfo> _extractComorbidities(List<Condition> conditions) {
    final comorbidities = <ComorbidityInfo>[];
    for (final condition in conditions) {
      final codings = condition.code?.coding ?? [];
      final isCancer = codings.any((c) {
        final code = c.code?.valueString;
        return code != null && (code.startsWith('C') || _isCancerSnomed(code));
      });

      if (!isCancer) {
        comorbidities.add(ComorbidityInfo(
          name: condition.code?.text?.valueString ??
              codings.firstOrNull?.display?.valueString ??
              'Unknown condition',
          code: codings.firstOrNull?.code?.valueString,
          isActive: condition.clinicalStatus?.coding?.any(
                (c) => c.code?.valueString == 'active',
              ) ??
              true,
        ));
      }
    }
    return comorbidities;
  }
}
