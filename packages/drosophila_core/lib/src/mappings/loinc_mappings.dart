/// Mappings from common lab name variants to LOINC codes.
///
/// Based on analysis of eligibility criteria from cancer clinical trials.
const Map<String, LoincMapping> labLoincMappings = {
  // Complete blood count
  'anc': LoincMapping('751-8', 'Absolute Neutrophil Count', 'cells/uL'),
  'absolute neutrophil count':
      LoincMapping('751-8', 'Absolute Neutrophil Count', 'cells/uL'),
  'neutrophil count':
      LoincMapping('751-8', 'Absolute Neutrophil Count', 'cells/uL'),
  'neutrophils':
      LoincMapping('751-8', 'Absolute Neutrophil Count', 'cells/uL'),
  'wbc': LoincMapping('6690-2', 'White Blood Cell Count', 'cells/uL'),
  'white blood cell':
      LoincMapping('6690-2', 'White Blood Cell Count', 'cells/uL'),
  'white blood cell count':
      LoincMapping('6690-2', 'White Blood Cell Count', 'cells/uL'),
  'leukocytes':
      LoincMapping('6690-2', 'White Blood Cell Count', 'cells/uL'),
  'platelets': LoincMapping('777-3', 'Platelet Count', 'cells/uL'),
  'platelet count': LoincMapping('777-3', 'Platelet Count', 'cells/uL'),
  'hemoglobin': LoincMapping('718-7', 'Hemoglobin', 'g/dL'),
  'hgb': LoincMapping('718-7', 'Hemoglobin', 'g/dL'),
  'hb': LoincMapping('718-7', 'Hemoglobin', 'g/dL'),
  'hematocrit': LoincMapping('4544-3', 'Hematocrit', '%'),
  'hct': LoincMapping('4544-3', 'Hematocrit', '%'),
  'lymphocytes': LoincMapping('731-0', 'Lymphocyte Count', 'cells/uL'),
  'alc': LoincMapping('731-0', 'Lymphocyte Count', 'cells/uL'),
  'absolute lymphocyte count':
      LoincMapping('731-0', 'Lymphocyte Count', 'cells/uL'),

  // Metabolic panel / renal
  'creatinine': LoincMapping('2160-0', 'Creatinine', 'mg/dL'),
  'serum creatinine': LoincMapping('2160-0', 'Creatinine', 'mg/dL'),
  'creatinine clearance':
      LoincMapping('2164-2', 'Creatinine Clearance', 'mL/min'),
  'crcl': LoincMapping('2164-2', 'Creatinine Clearance', 'mL/min'),
  'gfr': LoincMapping('33914-3', 'eGFR', 'mL/min/1.73m2'),
  'egfr': LoincMapping('33914-3', 'eGFR', 'mL/min/1.73m2'),
  'estimated glomerular filtration rate':
      LoincMapping('33914-3', 'eGFR', 'mL/min/1.73m2'),
  'bun': LoincMapping('3094-0', 'BUN', 'mg/dL'),
  'blood urea nitrogen': LoincMapping('3094-0', 'BUN', 'mg/dL'),

  // Hepatic
  'alt': LoincMapping('1742-6', 'ALT', 'U/L'),
  'sgpt': LoincMapping('1742-6', 'ALT', 'U/L'),
  'alanine aminotransferase': LoincMapping('1742-6', 'ALT', 'U/L'),
  'ast': LoincMapping('1920-8', 'AST', 'U/L'),
  'sgot': LoincMapping('1920-8', 'AST', 'U/L'),
  'aspartate aminotransferase': LoincMapping('1920-8', 'AST', 'U/L'),
  'total bilirubin': LoincMapping('1975-2', 'Total Bilirubin', 'mg/dL'),
  'bilirubin': LoincMapping('1975-2', 'Total Bilirubin', 'mg/dL'),
  'tbili': LoincMapping('1975-2', 'Total Bilirubin', 'mg/dL'),
  'direct bilirubin': LoincMapping('1968-7', 'Direct Bilirubin', 'mg/dL'),
  'alkaline phosphatase':
      LoincMapping('6768-6', 'Alkaline Phosphatase', 'U/L'),
  'alp': LoincMapping('6768-6', 'Alkaline Phosphatase', 'U/L'),
  'albumin': LoincMapping('1751-7', 'Albumin', 'g/dL'),
  'serum albumin': LoincMapping('1751-7', 'Albumin', 'g/dL'),

  // Coagulation
  'inr': LoincMapping('6301-6', 'INR', null),
  'pt': LoincMapping('5902-2', 'Prothrombin Time', 'seconds'),
  'ptt': LoincMapping('3173-2', 'aPTT', 'seconds'),
  'aptt': LoincMapping('3173-2', 'aPTT', 'seconds'),

  // Cardiac
  'troponin': LoincMapping('6598-7', 'Troponin T', 'ng/mL'),
  'bnp': LoincMapping('30934-4', 'BNP', 'pg/mL'),

  // Thyroid
  'tsh': LoincMapping('3016-3', 'TSH', 'mIU/L'),

  // Other
  'ldh': LoincMapping('2532-0', 'LDH', 'U/L'),
  'lactate dehydrogenase': LoincMapping('2532-0', 'LDH', 'U/L'),
  'uric acid': LoincMapping('3084-1', 'Uric Acid', 'mg/dL'),
  'potassium': LoincMapping('2823-3', 'Potassium', 'mEq/L'),
  'sodium': LoincMapping('2951-2', 'Sodium', 'mEq/L'),
  'calcium': LoincMapping('17861-6', 'Calcium', 'mg/dL'),
  'magnesium': LoincMapping('19123-9', 'Magnesium', 'mg/dL'),
  'phosphorus': LoincMapping('2777-1', 'Phosphorus', 'mg/dL'),
  'glucose': LoincMapping('2345-7', 'Glucose', 'mg/dL'),
  'hba1c': LoincMapping('4548-4', 'HbA1c', '%'),
  'hemoglobin a1c': LoincMapping('4548-4', 'HbA1c', '%'),
};

/// A LOINC code mapping with display name and standard unit.
class LoincMapping {
  const LoincMapping(this.code, this.display, this.unit);

  final String code;
  final String display;
  final String? unit;
}
