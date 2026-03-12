import 'package:drosophila_core/src/models/criterion_category.dart';
import 'package:drosophila_core/src/parser/text_patterns.dart';

/// Classifies free-text eligibility criteria into categories using regex patterns.
class CriterionClassifier {
  /// Classify the given criterion text into a category.
  static CriterionCategory classify(String text) {
    final normalized = normalizeText(text);

    // Check each category's patterns (order matters — more specific first)
    if (_isPerformanceStatus(normalized)) {
      return CriterionCategory.performanceStatus;
    }
    if (_isPregnancy(normalized)) return CriterionCategory.pregnancy;
    if (_isDemographic(normalized)) return CriterionCategory.demographics;
    if (_isLab(normalized)) return CriterionCategory.labs;
    if (_isBiomarker(normalized)) return CriterionCategory.biomarkers;
    if (_isStaging(normalized)) return CriterionCategory.staging;
    if (_isPriorTherapy(normalized)) return CriterionCategory.priorTherapy;
    if (_isCardiac(normalized)) return CriterionCategory.cardiac;
    if (_isInfection(normalized)) return CriterionCategory.infection;
    if (_isCns(normalized)) return CriterionCategory.cns;
    if (_isConsent(normalized)) return CriterionCategory.consent;
    if (_isComorbidity(normalized)) return CriterionCategory.comorbidities;

    return CriterionCategory.other;
  }

  static bool _isDemographic(String text) => _demographicPattern.hasMatch(text);

  static final _demographicPattern = RegExp(
    r'\b(?:age|years?\s*(?:of\s+age|old)|male|female|sex|gender|'
    r'(?:men|women|man|woman)\b|life expectancy)',
  );

  static bool _isPerformanceStatus(String text) =>
      _performancePattern.hasMatch(text);

  static final _performancePattern = RegExp(
    r'\b(?:ecog|karnofsky|kps|performance\s+status|performance\s+score)',
  );

  static bool _isLab(String text) => _labPattern.hasMatch(text);

  static final _labPattern = RegExp(
    r'\b(?:anc|absolute\s+neutrophil|wbc|white\s+blood|platelet|hemoglobin|'
    r'hgb|hematocrit|hct|creatinine|crcl|gfr|egfr|bun|alt|sgpt|ast|sgot|'
    r'bilirubin|alkaline\s+phosphatase|alp|albumin|inr|pt\b|ptt|aptt|'
    r'ldh|lactate\s+dehydrogenase|tsh|potassium|sodium|calcium|magnesium|'
    r'phosphorus|glucose|hba1c|hemoglobin\s+a1c|lymphocyte|alc|'
    r'neutrophil\s+count|uln|lln|'
    r'adequate\s+(?:bone\s+marrow|organ|hematologic|renal|hepatic|liver)\s+function|'
    r'(?:renal|hepatic|liver|bone\s+marrow|hematologic)\s+function)\b',
  );

  static bool _isStaging(String text) => _stagingPattern.hasMatch(text);

  static final _stagingPattern = RegExp(
    r'\b(?:stage\s*[0-4ivxIVX]+[a-c]?|tnm|ajcc|'
    r'(?:locally\s+)?advanced|metastatic|unresectable|'
    r'(?:t[0-4x]|n[0-3x]|m[01x])\b)',
  );

  static bool _isBiomarker(String text) => _biomarkerPattern.hasMatch(text);

  static final _biomarkerPattern = RegExp(
    r'\b(?:her2|erbb2|estrogen\s+receptor|progesterone\s+receptor|'
    r'pd-?l1|msi|microsatellite|mmr|mismatch\s+repair|'
    r'tmb|tumor\s+mutational|brca[12]?|kras|egfr\s+(?:mut|exon)|'
    r'braf|alk\s+(?:rearrang|fusion|positive|negative)|'
    r'ros1|ntrk|pik3ca|'
    r'(?:triple|hormone\s+receptor)\s*[-\s]?\s*(?:positive|negative)|'
    r'(?:er|pr|her2)[+\-/])\b',
  );

  static bool _isPriorTherapy(String text) => _therapyPattern.hasMatch(text);

  static final _therapyPattern = RegExp(
    r'\b(?:prior\s+(?:therapy|treatment|regimen|chemo|radiation|surgery|line)|'
    r'previous\s+(?:therapy|treatment|regimen)|'
    r'(?:first|second|third|1st|2nd|3rd)\s*[-\s]?\s*line|'
    r'(?:neo)?adjuvant|lines?\s+of\s+(?:therapy|treatment)|'
    r'chemotherapy|immunotherapy|radiation\s+therapy|'
    r'(?:systemic|anti-?cancer)\s+(?:therapy|treatment)|'
    r'washout\s+period|half-?lives?)\b',
  );

  static bool _isCardiac(String text) => _cardiacPattern.hasMatch(text);

  static final _cardiacPattern = RegExp(
    r'\b(?:lvef|left\s+ventricular|ejection\s+fraction|'
    r'qtc|qt\s+interval|cardiac|heart\s+failure|'
    r'myocardial\s+infarction|angina|arrhythmia|'
    r'echocardiogram|muga|troponin|bnp)\b',
  );

  static bool _isInfection(String text) => _infectionPattern.hasMatch(text);

  static final _infectionPattern = RegExp(
    r'\b(?:hiv|hepatitis|hbv|hcv|hbsag|'
    r'human\s+immunodeficiency|'
    r'active\s+infection|tuberculosis|tb\b)\b',
  );

  static bool _isPregnancy(String text) => _pregnancyPattern.hasMatch(text);

  static final _pregnancyPattern = RegExp(
    r'\b(?:pregnan\w*|breast\s*feed\w*|lactat\w*|nursing|'
    r'contracepti\w*|childbearing\s+potential|'
    r'(?:negative|positive)\s+pregnancy\s+test|'
    r'(?:serum|urine)\s+(?:hcg|pregnancy))',
  );

  static bool _isCns(String text) => _cnsPattern.hasMatch(text);

  static final _cnsPattern = RegExp(
    r'\b(?:cns\s+metast\w*|brain\s+metast\w*|leptomeningeal|'
    r'central\s+nervous\s+system|spinal\s+cord)',
  );

  static bool _isConsent(String text) => _consentPattern.hasMatch(text);

  static final _consentPattern = RegExp(
    r'\b(?:informed\s+consent|willing\s+(?:to|and\s+able)|'
    r'ability\s+to\s+(?:understand|comply|provide)|'
    r'(?:provide|sign|give)\s+(?:written\s+)?(?:informed\s+)?consent|'
    r'comply\s+with|adherence\s+to|'
    r'institutional\s+review\s+board|irb)\b',
  );

  static bool _isComorbidity(String text) =>
      _comorbidityPattern.hasMatch(text);

  static final _comorbidityPattern = RegExp(
    r'\b(?:autoimmune\s+disease|interstitial\s+lung|'
    r'organ\s+transplant|diabetes|seizure|'
    r'(?:active|uncontrolled|concurrent)\s+(?:malignancy|cancer|disease)|'
    r'second(?:ary)?\s+malignan)\b',
  );
}
