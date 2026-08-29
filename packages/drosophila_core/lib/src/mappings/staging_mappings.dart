/// Standard AJCC/TNM staging values and their normalized forms.
library;

/// Maps free-text stage mentions to normalized stage strings.
const Map<String, String> stageNormalization = {
  // Stage 0
  'stage 0': '0',
  'stage0': '0',
  'tis': '0',
  'in situ': '0',

  // Stage I
  'stage i': 'I',
  'stage 1': 'I',
  'stage1': 'I',
  'stage ia': 'IA',
  'stage 1a': 'IA',
  'stage ib': 'IB',
  'stage 1b': 'IB',

  // Stage II
  'stage ii': 'II',
  'stage 2': 'II',
  'stage2': 'II',
  'stage iia': 'IIA',
  'stage 2a': 'IIA',
  'stage iib': 'IIB',
  'stage 2b': 'IIB',
  'stage iic': 'IIC',
  'stage 2c': 'IIC',

  // Stage III
  'stage iii': 'III',
  'stage 3': 'III',
  'stage3': 'III',
  'stage iiia': 'IIIA',
  'stage 3a': 'IIIA',
  'stage iiib': 'IIIB',
  'stage 3b': 'IIIB',
  'stage iiic': 'IIIC',
  'stage 3c': 'IIIC',

  // Stage IV
  'stage iv': 'IV',
  'stage 4': 'IV',
  'stage4': 'IV',
  'stage iva': 'IVA',
  'stage 4a': 'IVA',
  'stage ivb': 'IVB',
  'stage 4b': 'IVB',
  'stage ivc': 'IVC',
  'stage 4c': 'IVC',

  // Metastatic
  'metastatic': 'IV',
  'advanced': 'III', // often means III or IV
  'locally advanced': 'III',
  'early stage': 'I',
  'early-stage': 'I',
};

/// Stage ordering for comparison (higher number = more advanced).
const Map<String, int> stageOrder = {
  '0': 0,
  'I': 1,
  'IA': 1,
  'IB': 1,
  'II': 2,
  'IIA': 2,
  'IIB': 2,
  'IIC': 2,
  'III': 3,
  'IIIA': 3,
  'IIIB': 3,
  'IIIC': 3,
  'IV': 4,
  'IVA': 4,
  'IVB': 4,
  'IVC': 4,
};

/// SNOMED codes for TNM staging.
class StagingCodes {
  static const String ajccStageGroupSystem = 'http://cancerstaging.org';
  static const String snomedSystem = 'http://snomed.info/sct';

  /// SNOMED code for TNM clinical stage group.
  static const String clinicalStageGroup = '399537006';

  /// SNOMED code for TNM pathological stage group.
  static const String pathologicalStageGroup = '399588009';

  /// mCODE profile URL for TNM stage group.
  static const String mcodeStageGroupProfile =
      'http://hl7.org/fhir/us/mcode/StructureDefinition/mcode-tnm-stage-group';
}
