/// Categories for clinical trial eligibility criteria.
enum CriterionCategory {
  /// Age, sex, gender demographics
  demographics,

  /// Laboratory test requirements (CBC, metabolic panel, etc.)
  labs,

  /// Cancer staging (AJCC/TNM)
  staging,

  /// Tumor biomarkers (HER2, ER, PR, PD-L1, etc.)
  biomarkers,

  /// ECOG or Karnofsky performance status
  performanceStatus,

  /// Prior therapy requirements or exclusions
  priorTherapy,

  /// Cardiac function (LVEF, QTc, etc.)
  cardiac,

  /// Infection-related criteria (HIV, HBV, HCV)
  infection,

  /// Other comorbidities
  comorbidities,

  /// Pregnancy/contraception requirements
  pregnancy,

  /// CNS metastases criteria
  cns,

  /// Consent/compliance criteria (skip/noise)
  consent,

  /// Anything that doesn't fit other categories
  other,
}
