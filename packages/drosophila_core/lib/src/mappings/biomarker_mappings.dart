/// Mappings from biomarker name variants to standard codes.
const Map<String, BiomarkerMapping> biomarkerMappings = {
  // Breast cancer
  'her2': BiomarkerMapping('85319-2', 'HER2', 'LOINC'),
  'her2/neu': BiomarkerMapping('85319-2', 'HER2', 'LOINC'),
  'erbb2': BiomarkerMapping('85319-2', 'HER2', 'LOINC'),
  'er': BiomarkerMapping('85337-4', 'Estrogen Receptor', 'LOINC'),
  'estrogen receptor':
      BiomarkerMapping('85337-4', 'Estrogen Receptor', 'LOINC'),
  'pr': BiomarkerMapping('85339-0', 'Progesterone Receptor', 'LOINC'),
  'progesterone receptor':
      BiomarkerMapping('85339-0', 'Progesterone Receptor', 'LOINC'),

  // Immunotherapy
  'pd-l1': BiomarkerMapping('85147-7', 'PD-L1', 'LOINC'),
  'pdl1': BiomarkerMapping('85147-7', 'PD-L1', 'LOINC'),
  'pd-1': BiomarkerMapping('85147-7', 'PD-L1', 'LOINC'),
  'tps': BiomarkerMapping('85147-7', 'PD-L1 TPS', 'LOINC'),
  'cps': BiomarkerMapping('96362-1', 'PD-L1 CPS', 'LOINC'),

  // Microsatellite instability / mismatch repair
  'msi': BiomarkerMapping('81695-9', 'MSI', 'LOINC'),
  'microsatellite instability':
      BiomarkerMapping('81695-9', 'MSI', 'LOINC'),
  'mmr': BiomarkerMapping('81695-9', 'MMR', 'LOINC'),
  'mismatch repair': BiomarkerMapping('81695-9', 'MMR', 'LOINC'),

  // Genomic
  'tmb': BiomarkerMapping('94076-7', 'TMB', 'LOINC'),
  'tumor mutational burden': BiomarkerMapping('94076-7', 'TMB', 'LOINC'),
  'brca1': BiomarkerMapping('HGNC:1100', 'BRCA1', 'HGNC'),
  'brca2': BiomarkerMapping('HGNC:1101', 'BRCA2', 'HGNC'),
  'brca': BiomarkerMapping('HGNC:1100', 'BRCA1/2', 'HGNC'),
  'kras': BiomarkerMapping('HGNC:6407', 'KRAS', 'HGNC'),
  'egfr': BiomarkerMapping('HGNC:3236', 'EGFR', 'HGNC'),
  'braf': BiomarkerMapping('HGNC:1097', 'BRAF', 'HGNC'),
  'alk': BiomarkerMapping('HGNC:427', 'ALK', 'HGNC'),
  'ros1': BiomarkerMapping('HGNC:10261', 'ROS1', 'HGNC'),
  'ntrk': BiomarkerMapping('HGNC:8031', 'NTRK', 'HGNC'),
  'pik3ca': BiomarkerMapping('HGNC:8975', 'PIK3CA', 'HGNC'),
};

/// A biomarker code mapping.
class BiomarkerMapping {
  const BiomarkerMapping(this.code, this.display, this.system);

  final String code;
  final String display;
  final String system; // "LOINC", "HGNC", "SNOMED"
}
