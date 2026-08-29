import 'package:drosophila_core/drosophila_core.dart';

/// Sample patient profiles for demo mode.
final Map<String, PatientProfile> samplePatients = {
  'Maria Santos': _mariaSantos,
  'James Chen': _jamesChen,
  'Aisha Williams': _aishaWilliams,
};

const _mariaSantos = PatientProfile(
  patientId: 'demo-patient-1',
  age: 52,
  sex: PatientSex.female,
  primaryCancerCondition: CancerCondition(
    code: 'C50.9',
    display: 'Breast cancer',
    bodySite: 'Left breast',
    histology: 'Invasive ductal carcinoma',
  ),
  staging: [
    StagingInfo(
      stage: 'Stage IIIA',
      tCategory: 'T2',
      nCategory: 'N2',
      mCategory: 'M0',
      system: 'AJCC',
    ),
  ],
  biomarkers: [
    BiomarkerResult(name: 'HER2', loincCode: '85319-2', status: 'positive'),
    BiomarkerResult(
      name: 'Estrogen Receptor',
      loincCode: '85337-4',
      status: 'positive',
    ),
    BiomarkerResult(
      name: 'Progesterone Receptor',
      loincCode: '85339-0',
      status: 'positive',
    ),
    BiomarkerResult(name: 'PD-L1', loincCode: '85147-7', value: 45, unit: '%'),
  ],
  labResults: [
    LabResult(name: 'ANC', loincCode: '751-8', value: 2500, unit: 'cells/uL'),
    LabResult(
      name: 'Hemoglobin',
      loincCode: '718-7',
      value: 11.2,
      unit: 'g/dL',
    ),
    LabResult(
      name: 'Platelets',
      loincCode: '777-3',
      value: 195000,
      unit: 'cells/uL',
    ),
    LabResult(
      name: 'Creatinine',
      loincCode: '2160-0',
      value: 0.9,
      unit: 'mg/dL',
    ),
    LabResult(name: 'ALT', loincCode: '1742-6', value: 28, unit: 'U/L'),
    LabResult(name: 'AST', loincCode: '1920-8', value: 24, unit: 'U/L'),
    LabResult(
      name: 'Total Bilirubin',
      loincCode: '1975-2',
      value: 0.8,
      unit: 'mg/dL',
    ),
  ],
  performanceStatus: PerformanceStatus(score: 1),
  medications: [
    MedicationInfo(name: 'Trastuzumab', status: 'active'),
    MedicationInfo(name: 'Letrozole', status: 'active'),
    MedicationInfo(name: 'Doxorubicin', status: 'completed'),
    MedicationInfo(name: 'Cyclophosphamide', status: 'completed'),
    MedicationInfo(name: 'Paclitaxel', status: 'completed'),
  ],
  priorLinesOfTherapy: 2,
);

const _jamesChen = PatientProfile(
  patientId: 'demo-patient-2',
  age: 67,
  sex: PatientSex.male,
  primaryCancerCondition: CancerCondition(
    code: 'C34.1',
    display: 'Non-small cell lung cancer',
    bodySite: 'Right upper lobe',
    histology: 'Adenocarcinoma',
  ),
  staging: [
    StagingInfo(
      stage: 'Stage IV',
      tCategory: 'T3',
      nCategory: 'N2',
      mCategory: 'M1a',
      system: 'AJCC',
    ),
  ],
  biomarkers: [
    BiomarkerResult(name: 'EGFR', status: 'positive'),
    BiomarkerResult(name: 'PD-L1', loincCode: '85147-7', value: 80, unit: '%'),
    BiomarkerResult(name: 'ALK', status: 'negative'),
  ],
  labResults: [
    LabResult(name: 'ANC', loincCode: '751-8', value: 3200, unit: 'cells/uL'),
    LabResult(
      name: 'Hemoglobin',
      loincCode: '718-7',
      value: 13.1,
      unit: 'g/dL',
    ),
    LabResult(
      name: 'Platelets',
      loincCode: '777-3',
      value: 220000,
      unit: 'cells/uL',
    ),
    LabResult(
      name: 'Creatinine',
      loincCode: '2160-0',
      value: 1.1,
      unit: 'mg/dL',
    ),
  ],
  performanceStatus: PerformanceStatus(score: 1),
  medications: [
    MedicationInfo(name: 'Osimertinib', status: 'completed'),
    MedicationInfo(name: 'Carboplatin', status: 'completed'),
    MedicationInfo(name: 'Pemetrexed', status: 'completed'),
    MedicationInfo(name: 'Pembrolizumab', status: 'active'),
  ],
  priorLinesOfTherapy: 2,
);

const _aishaWilliams = PatientProfile(
  patientId: 'demo-patient-3',
  age: 44,
  sex: PatientSex.female,
  primaryCancerCondition: CancerCondition(
    code: 'C50.9',
    display: 'Breast cancer',
    bodySite: 'Right breast',
    histology: 'Invasive ductal carcinoma',
  ),
  staging: [
    StagingInfo(
      stage: 'Stage IIB',
      tCategory: 'T2',
      nCategory: 'N1',
      mCategory: 'M0',
      system: 'AJCC',
    ),
  ],
  biomarkers: [
    BiomarkerResult(name: 'HER2', loincCode: '85319-2', status: 'negative'),
    BiomarkerResult(
      name: 'Estrogen Receptor',
      loincCode: '85337-4',
      status: 'negative',
    ),
    BiomarkerResult(
      name: 'Progesterone Receptor',
      loincCode: '85339-0',
      status: 'negative',
    ),
  ],
  labResults: [
    LabResult(name: 'ANC', loincCode: '751-8', value: 4100, unit: 'cells/uL'),
    LabResult(
      name: 'Hemoglobin',
      loincCode: '718-7',
      value: 12.8,
      unit: 'g/dL',
    ),
    LabResult(
      name: 'Platelets',
      loincCode: '777-3',
      value: 310000,
      unit: 'cells/uL',
    ),
    LabResult(
      name: 'Creatinine',
      loincCode: '2160-0',
      value: 0.7,
      unit: 'mg/dL',
    ),
    LabResult(name: 'ALT', loincCode: '1742-6', value: 19, unit: 'U/L'),
    LabResult(name: 'AST', loincCode: '1920-8', value: 22, unit: 'U/L'),
  ],
  performanceStatus: PerformanceStatus(score: 0),
  medications: [
    MedicationInfo(name: 'Doxorubicin', status: 'completed'),
    MedicationInfo(name: 'Cyclophosphamide', status: 'completed'),
  ],
  priorLinesOfTherapy: 1,
);
