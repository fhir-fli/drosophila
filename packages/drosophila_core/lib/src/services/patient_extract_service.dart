import 'dart:convert';

import 'package:drosophila_core/src/models/patient_profile.dart';
import 'package:fhir_r4/fhir_r4.dart';
import 'package:fhir_r4_at_rest/fhir_r4_at_rest.dart';
import 'package:meta/meta.dart';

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

    // Started together, awaited individually. Future.wait over heterogeneous
    // futures erases the element types to Object?, so every result had to be
    // cast blind; a fetch returning something unexpected surfaced as a
    // TypeError here rather than as the failure it was. This keeps the
    // requests in flight at the same time and keeps the static types.
    final patientRequest = _fetchPatient(base, patientId);
    final conditionsRequest = _fetchConditions(base, patientId);
    final observationsRequest = _fetchObservations(base, patientId);
    final medicationsRequest = _fetchMedicationRequests(base, patientId);
    final proceduresRequest = _fetchProcedures(base, patientId);

    final patient = await patientRequest;
    final conditions = await conditionsRequest;
    final observations = await observationsRequest;
    final medications = await medicationsRequest;
    final procedures = await proceduresRequest;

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
    } on Object catch (_) {
      // The server's reply and JSON are not ours: whatever the request or the
      // model rejects means no patient.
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
    } on Object catch (_) {
      // The server's reply and JSON are not ours: whatever the request or the
      // model rejects is an empty result.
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
    } on Object catch (_) {
      // The server's reply and JSON are not ours: whatever the request or the
      // model rejects is an empty result.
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
    } on Object catch (_) {
      // The server's reply and JSON are not ours: whatever the request or the
      // model rejects is an empty result.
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
    } on Object catch (_) {
      // The server's reply and JSON are not ours: whatever the request or the
      // model rejects is an empty result.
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
    final extractedMeds = _extractMedications(medications);

    return PatientProfile(
      patientId: patientId,
      age: _extractAge(patient),
      sex: _extractSex(patient),
      primaryCancerCondition: _extractCancerCondition(conditions),
      staging: _extractStaging(observations),
      biomarkers: _extractBiomarkers(observations),
      labResults: _extractLabs(observations),
      performanceStatus: _extractPerformanceStatus(observations),
      medications: extractedMeds,
      procedures: _extractProcedures(procedures),
      comorbidities: _extractComorbidities(conditions),
      priorLinesOfTherapy: _estimatePriorLines(extractedMeds),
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
    for (final condition in conditions) {
      final codings = condition.code?.coding ?? [];
      for (final coding in codings) {
        final code = coding.code?.valueString;
        final system = coding.system?.valueString;
        if (code == null) continue;

        final isCancer =
            isIcd10Cancer(code, system) || isSnomedCancer(code, system);
        if (isCancer) {
          return CancerCondition(
            code: code,
            display: coding.display?.valueString ??
                condition.code?.text?.valueString,
            bodySite: condition.bodySite?.firstOrNull?.text?.valueString,
            histology: condition.bodySite?.firstOrNull?.coding?.firstOrNull
                ?.display?.valueString,
          );
        }
      }
    }
    return null;
  }

  /// Check ICD-10-CM malignant neoplasm ranges:
  /// C00-C96 malignant neoplasms, D00-D09 in situ, D37-D48 uncertain.
  @visibleForTesting
  static bool isIcd10Cancer(String code, String? system) {
    if (system != null && !system.contains('icd') && !system.contains('ICD')) {
      // Only apply ICD logic to ICD-coded systems
      if (!system.contains('2.16.840.1.113883.6.90')) return false;
    }
    final upper = code.toUpperCase();
    if (upper.length < 3) return false;
    final prefix = upper.substring(0, 3);

    // C00-C96: Malignant neoplasms
    if (upper.startsWith('C')) {
      final num = int.tryParse(prefix.substring(1));
      return num != null && num >= 0 && num <= 96;
    }
    // D00-D09: In situ neoplasms
    if (upper.startsWith('D0')) {
      final num = int.tryParse(prefix.substring(1));
      return num != null && num >= 0 && num <= 9;
    }
    // D37-D48: Uncertain behavior neoplasms
    if (upper.startsWith('D')) {
      final num = int.tryParse(prefix.substring(1));
      return num != null && num >= 37 && num <= 48;
    }
    return false;
  }

  /// Check against known mCODE SNOMED cancer codes.
  ///
  /// Based on the mCODE PrimaryCancerConditionVS value set, which includes
  /// descendants of SNOMED 363346000 (Malignant neoplastic disease).
  @visibleForTesting
  static bool isSnomedCancer(String code, String? system) {
    if (system != null &&
        !system.contains('snomed') &&
        !system.contains('SNOMED') &&
        !system.contains('2.16.840.1.113883.6.96')) {
      return false;
    }
    return _snomedCancerCodes.contains(code);
  }

  /// Curated mCODE SNOMED cancer codes — descendants of 363346000
  /// (Malignant neoplastic disease) most commonly found in US EHR data.
  static const _snomedCancerCodes = <String>{
    // Root
    '363346000', // Malignant neoplastic disease

    // Breast
    '254837009', // Malignant tumor of breast
    '254838004', // Carcinoma of breast
    '408643008', // Invasive ductal carcinoma of breast
    '278054005', // Lobular carcinoma of breast
    '706970001', // Triple negative malignant neoplasm of breast
    '286895009', // Carcinoma of breast - upper, outer quadrant
    '708921005', // Carcinoma of central portion of breast
    '109888004', // Lobular carcinoma in situ of breast
    '109889007', // Intraductal carcinoma in situ of breast
    '254843004', // Inflammatory carcinoma of breast
    '444604002', // HER2 positive carcinoma of breast
    '441233005', // HER2 negative carcinoma of breast
    '429740004', // Primary malignant neoplasm of breast
    '1162609005', // HR positive HER2 negative breast cancer

    // Lung
    '363358000', // Malignant tumor of lung
    '254637007', // Non-small cell lung cancer
    '254632001', // Small cell carcinoma of lung
    '254626006', // Adenocarcinoma of lung
    '254634000', // Squamous cell carcinoma of lung
    '254633006', // Squamous cell carcinoma of lung
    '448993007', // Carcinoma of lung
    '254622008', // Carcinoma of bronchus
    '93880001', // Primary malignant neoplasm of lung
    '109371002', // Overlapping malignant neoplasm of bronchus and lung
    '372111007', // Carcinoma of lower lobe of lung
    '372120003', // Carcinoma of main bronchus
    '703221003', // Large cell neuroendocrine carcinoma of lung

    // Colorectal
    '363406005', // Malignant tumor of colon
    '363351006', // Malignant tumor of rectum
    '269533000', // Carcinoma of colon
    '254582000', // Adenocarcinoma of rectum
    '285312008', // Carcinoma of sigmoid colon
    '363350007', // Malignant tumor of cecum
    '408645001', // Adenocarcinoma of large intestine
    '93980002', // Primary malignant neoplasm of rectosigmoid junction
    '363352004', // Malignant tumor of anal canal
    '285310000', // Carcinoma of anal canal
    '363510005', // Malignant tumor of large intestine
    '93761005', // Primary malignant neoplasm of colon
    '93854002', // Primary malignant neoplasm of rectum
    '363414004', // Malignant tumor of sigmoid colon
    '363413005', // Malignant tumor of ascending colon
    '363412000', // Malignant tumor of transverse colon
    '109838007', // Colorectal cancer

    // Prostate
    '399068003', // Malignant tumor of prostate
    '254900004', // Carcinoma of prostate
    '399490008', // Adenocarcinoma of prostate
    '93974005', // Primary malignant neoplasm of prostate
    '396198006', // Castration-resistant prostate cancer

    // Skin - melanoma
    '93655004', // Malignant melanoma of skin
    '372244006', // Malignant melanoma
    '372130007', // Malignant neoplasm of skin
    '93225001', // Malignant melanoma of skin of face
    '93651008', // Malignant melanoma of skin of trunk
    '269578002', // Malignant melanoma of head and neck
    '269581007', // Malignant melanoma of lower limb
    '188045003', // Malignant melanoma of scalp

    // Skin - non-melanoma
    '254701007', // Basal cell carcinoma of skin
    '402815007', // Squamous cell carcinoma of skin
    '254651007', // Squamous cell carcinoma of skin
    '253001006', // Merkel cell carcinoma

    // Pancreas
    '363418001', // Malignant tumor of pancreas
    '372142002', // Carcinoma of pancreas
    '372003004', // Primary malignant neoplasm of pancreas
    '700423003', // Adenocarcinoma of pancreas
    '187791002', // Malignant neoplasm of body of pancreas
    '187792009', // Malignant neoplasm of tail of pancreas
    '187793004', // Malignant neoplasm of pancreatic duct

    // Kidney / renal
    '363518003', // Malignant tumor of kidney
    '702391001', // Renal cell carcinoma
    '254915003', // Clear cell renal cell carcinoma
    '408642003', // Transitional cell carcinoma of kidney
    '41607009', // Renal cell carcinoma

    // Bladder
    '399326009', // Bladder cancer
    '255108000', // Carcinoma of bladder
    '255109008', // Transitional cell carcinoma of bladder
    '363432004', // Malignant tumor of urinary bladder

    // Stomach / gastric
    '363349002', // Malignant tumor of stomach
    '372143007', // Carcinoma of stomach
    '408647009', // Adenocarcinoma of stomach
    '187732006', // Malignant neoplasm of cardia of stomach
    '187734007', // Malignant neoplasm of gastro-esophageal junction

    // Esophageal
    '363402007', // Malignant tumor of esophagus
    '372138000', // Carcinoma of esophagus
    '276804009', // Squamous cell carcinoma of esophagus
    '363355002', // Malignant tumor of esophagus

    // Liver / hepatobiliary
    '93870000', // Malignant neoplasm of liver
    '95214007', // Primary malignant neoplasm of liver
    '109841003', // Hepatocellular carcinoma
    '363353009', // Malignant tumor of gallbladder
    '372140005', // Carcinoma of gallbladder
    '312104005', // Cholangiocarcinoma of biliary tract
    '109843000', // Cholangiocarcinoma

    // Ovarian
    '363443007', // Malignant tumor of ovary
    '93934004', // Primary malignant neoplasm of ovary

    // Uterine / endometrial
    '371973000', // Malignant tumor of uterus
    '188192002', // Malignant neoplasm of endometrium
    '123845008', // Adenocarcinoma of endometrium
    '254878006', // Carcinoma of endometrium

    // Cervical
    '363354003', // Malignant tumor of cervix
    '285432005', // Carcinoma of cervix
    '423973006', // Carcinoma of uterine cervix, invasive
    '93941005', // Primary malignant neoplasm of cervix

    // Thyroid
    '363478007', // Malignant tumor of thyroid gland
    '448216007', // Carcinoma of thyroid
    '255032005', // Medullary carcinoma of thyroid
    '94098005', // Primary malignant neoplasm of thyroid gland
    '255029009', // Papillary thyroid carcinoma

    // Head & neck
    '363429002', // Malignant tumor of larynx
    '187692001', // Malignant neoplasm of nasopharynx
    '405822008', // Squamous cell carcinoma of larynx
    '276952000', // Squamous cell carcinoma of tongue
    '276954004', // Squamous cell carcinoma of floor of mouth
    '307502000', // Squamous cell carcinoma of mouth
    '363505006', // Malignant tumor of pharynx
    '363401000', // Malignant tumor of oral cavity

    // Lymphoma
    '118601006', // Non-Hodgkin lymphoma
    '118599009', // Hodgkin disease
    '443487006', // Mantle cell lymphoma
    '400122007', // Cutaneous T-cell lymphoma
    '118618005', // Mycosis fungoides
    '404103001', // Diffuse large B-cell lymphoma
    '309691009', // Follicular lymphoma
    '118600007', // Malignant lymphoma

    // Leukemia
    '93143009', // Leukemia
    '91861009', // Acute myeloid leukemia
    '91860005', // Acute myeloid leukemia in remission
    '92818009', // Chronic myeloid leukemia
    '91857003', // Acute lymphoid leukemia
    '92814006', // Chronic lymphoid leukemia
    '118613001', // Hairy cell leukemia

    // Plasma cell / myeloproliferative
    '109989006', // Multiple myeloma
    '190818004', // Waldenstrom macroglobulinemia
    '109992005', // Polycythemia vera
    '109994006', // Essential thrombocythemia
    '109995007', // Myelodysplastic syndrome

    // Brain / CNS
    '363478001', // Malignant tumor of brain
    '393563007', // Glioblastoma multiforme
    '404041003', // Glioblastoma multiforme (alternate code)
    '254938000', // Astrocytoma of brain
    '93727008', // Primary malignant neoplasm of brain
    '428061005', // Malignant neoplasm of central nervous system

    // Sarcoma
    '424413001', // Sarcoma
    '424952003', // Sarcoma of soft tissue
    '443719001', // Leiomyosarcoma
    '254829001', // Liposarcoma
    '307576001', // Osteosarcoma of bone
    '76909002', // Ewing sarcoma
    '302847003', // Rhabdomyosarcoma
    '420120006', // Gastrointestinal stromal tumor

    // Testicular
    '363456001', // Malignant tumor of testis
    '93968000', // Primary malignant neoplasm of testis
    '443675005', // Seminoma

    // Other
    '109378008', // Mesothelioma
    '62564004', // Mesothelioma
    '432328008', // Neuroblastoma
    '444231005', // Thymoma
    '302849000', // Wilms tumor

    // Secondary / metastatic (common in EHR data)
    '94381002', // Secondary malignant neoplasm of liver
    '94391008', // Secondary malignant neoplasm of lung
    '94222008', // Secondary malignant neoplasm of bone
    '94225005', // Secondary malignant neoplasm of brain
    '94392001', // Secondary malignant neoplasm of lymph node
    '94602001', // Secondary malignant neoplasm of vertebral column
    '94260004', // Secondary malignant neoplasm of colon
    '94455000', // Secondary malignant neoplasm of ovary
    '94493005', // Secondary malignant neoplasm of pleura
    '94579000', // Secondary malignant neoplasm of skin
    '94360002', // Secondary malignant neoplasm of kidney
    '94161006', // Secondary malignant neoplasm of adrenal gland
    '94243009', // Secondary malignant neoplasm of CNS
  };

  List<StagingInfo> _extractStaging(List<Observation> observations) {
    final staging = <StagingInfo>[];

    // Collect individual T/N/M components keyed by system (clinical vs path)
    final tCategories = <String, String>{};
    final nCategories = <String, String>{};
    final mCategories = <String, String>{};

    for (final obs in observations) {
      final codings = obs.code.coding ?? [];
      for (final coding in codings) {
        final code = coding.code?.valueString;
        final value = obs.valueCodeableConcept?.text?.valueString ??
            obs.valueCodeableConcept?.coding?.firstOrNull?.display?.valueString;
        if (code == null || value == null) continue;

        switch (code) {
          // Stage group
          case '21908-9': // Pathological stage group
          case '21902-2': // Clinical stage group
            final system = code == '21908-9' ? 'pathological' : 'clinical';
            staging.add(StagingInfo(stage: value, system: system));
          // T category
          case '21905-5': // Clinical T
            tCategories['clinical'] = value;
          case '21899-0': // Pathological T
            tCategories['pathological'] = value;
          // N category
          case '21906-3': // Clinical N
            nCategories['clinical'] = value;
          case '21900-6': // Pathological N
            nCategories['pathological'] = value;
          // M category
          case '21907-1': // Clinical M
            mCategories['clinical'] = value;
          case '21901-4': // Pathological M
            mCategories['pathological'] = value;
        }
      }
    }

    // Merge T/N/M components into existing stage entries, or create new ones
    for (final system in {'clinical', 'pathological'}) {
      final t = tCategories[system];
      final n = nCategories[system];
      final m = mCategories[system];
      if (t == null && n == null && m == null) continue;

      final existing = staging.indexWhere((s) => s.system == system);
      if (existing >= 0) {
        final s = staging[existing];
        staging[existing] = StagingInfo(
          stage: s.stage,
          tCategory: s.tCategory ?? t,
          nCategory: s.nCategory ?? n,
          mCategory: s.mCategory ?? m,
          system: system,
        );
      } else {
        staging.add(
          StagingInfo(
            tCategory: t,
            nCategory: n,
            mCategory: m,
            system: system,
          ),
        );
      }
    }

    return staging;
  }

  List<BiomarkerResult> _extractBiomarkers(List<Observation> observations) {
    final biomarkers = <BiomarkerResult>[];
    const biomarkerCodes = {
      // Breast / general
      '85319-2': 'HER2',
      '85337-4': 'Estrogen Receptor',
      '85339-0': 'Progesterone Receptor',
      '85147-7': 'PD-L1',
      '81695-9': 'MSI',
      '94076-7': 'TMB',
      '29593-3': 'Ki-67',
      // Lung / solid tumor mutations
      '81704-9': 'EGFR',
      '81705-6': 'ALK',
      '81703-1': 'BRAF V600E',
      '81706-4': 'KRAS',
      '81708-0': 'ROS1',
      '94661-6': 'NTRK',
      // Hereditary
      '59041-4': 'BRCA1',
      '59066-1': 'BRCA2',
    };

    for (final obs in observations) {
      final codings = obs.code.coding ?? [];
      for (final coding in codings) {
        final code = coding.code?.valueString;
        if (code != null && biomarkerCodes.containsKey(code)) {
          biomarkers.add(
            BiomarkerResult(
              name: biomarkerCodes[code]!,
              loincCode: code,
              status: obs.valueCodeableConcept?.text?.valueString ??
                  obs.valueCodeableConcept?.coding?.firstOrNull?.display
                      ?.valueString,
              value: obs.valueQuantity?.value?.valueDouble,
              unit: obs.valueQuantity?.unit?.valueString,
            ),
          );
        }
      }
    }
    return biomarkers;
  }

  List<LabResult> _extractLabs(List<Observation> observations) {
    final labs = <LabResult>[];
    for (final obs in observations) {
      final categories = obs.category ?? [];
      final isLab = categories.any(
        (cat) =>
            cat.coding?.any(
              (c) => c.code?.valueString == 'laboratory',
            ) ??
            false,
      );

      if (!isLab) continue;

      final code = obs.code.coding?.firstOrNull?.code?.valueString ?? '';
      final display = obs.code.coding?.firstOrNull?.display?.valueString ??
          obs.code.text?.valueString ??
          'Unknown';

      labs.add(
        LabResult(
          name: display,
          loincCode: code,
          value: obs.valueQuantity?.value?.valueDouble,
          unit: obs.valueQuantity?.unit?.valueString,
          dateTime: obs.effectiveDateTime?.valueDateTime,
        ),
      );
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
                obs.valueCodeableConcept?.coding?.firstOrNull?.code
                        ?.valueString ??
                    '',
              );
          if (score != null) {
            return PerformanceStatus(
              score: score,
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
          req.medicationCodeableConcept?.coding?.firstOrNull?.display
              ?.valueString ??
          'Unknown medication';
      return MedicationInfo(
        name: name,
        code: req
            .medicationCodeableConcept?.coding?.firstOrNull?.code?.valueString,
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

  /// Estimate prior lines of therapy from completed medication courses.
  ///
  /// Each completed anti-cancer medication is counted as one line. This is
  /// a rough estimate — in practice, medications given concurrently (e.g.,
  /// carboplatin + pemetrexed) form a single line, but without reliable
  /// date overlap data we conservatively count distinct completed regimens.
  int? _estimatePriorLines(List<MedicationInfo> medications) {
    final completed =
        medications.where((m) => m.status == 'completed').toList();
    if (completed.isEmpty) return null;
    return completed.length;
  }

  List<ComorbidityInfo> _extractComorbidities(List<Condition> conditions) {
    final comorbidities = <ComorbidityInfo>[];
    for (final condition in conditions) {
      final codings = condition.code?.coding ?? [];
      final isCancer = codings.any((c) {
        final code = c.code?.valueString;
        final system = c.system?.valueString;
        return code != null &&
            (isIcd10Cancer(code, system) || isSnomedCancer(code, system));
      });

      if (!isCancer) {
        comorbidities.add(
          ComorbidityInfo(
            name: condition.code?.text?.valueString ??
                codings.firstOrNull?.display?.valueString ??
                'Unknown condition',
            code: codings.firstOrNull?.code?.valueString,
            isActive: condition.clinicalStatus?.coding?.any(
                  (c) => c.code?.valueString == 'active',
                ) ??
                true,
          ),
        );
      }
    }
    return comorbidities;
  }
}
