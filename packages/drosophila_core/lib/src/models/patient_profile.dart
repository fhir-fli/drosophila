import 'package:meta/meta.dart';

/// An mCODE-aligned snapshot of patient data extracted from FHIR resources.
@immutable
class PatientProfile {
  const PatientProfile({
    required this.patientId,
    this.age,
    this.sex,
    this.primaryCancerCondition,
    this.staging = const [],
    this.biomarkers = const [],
    this.labResults = const [],
    this.performanceStatus,
    this.medications = const [],
    this.procedures = const [],
    this.comorbidities = const [],
    this.priorLinesOfTherapy,
  });

  final String patientId;
  final int? age;
  final PatientSex? sex;

  /// Primary cancer condition (from mCODE PrimaryCancerCondition profile).
  final CancerCondition? primaryCancerCondition;

  /// TNM staging observations.
  final List<StagingInfo> staging;

  /// Tumor biomarker test results.
  final List<BiomarkerResult> biomarkers;

  /// Laboratory results.
  final List<LabResult> labResults;

  /// ECOG or Karnofsky performance status score.
  final PerformanceStatus? performanceStatus;

  /// Current and past medications.
  final List<MedicationInfo> medications;

  /// Procedures the patient has undergone.
  final List<ProcedureInfo> procedures;

  /// Comorbid conditions (non-cancer).
  final List<ComorbidityInfo> comorbidities;

  /// Number of prior systemic lines of therapy the patient has received.
  ///
  /// In oncology, a "line of therapy" is a distinct treatment regimen. When
  /// explicitly available from the EHR (e.g., documented in clinical notes or
  /// structured oncology data), this is used directly. Otherwise it can be
  /// estimated from completed medication courses.
  final int? priorLinesOfTherapy;

  @override
  String toString() => 'PatientProfile($patientId, age: $age, sex: $sex)';
}

enum PatientSex { male, female, other, unknown }

@immutable
class CancerCondition {
  const CancerCondition({
    this.code,
    this.display,
    this.bodySite,
    this.histology,
  });

  final String? code;
  final String? display;
  final String? bodySite;
  final String? histology;

  @override
  String toString() => display ?? code ?? 'Unknown cancer';
}

@immutable
class StagingInfo {
  const StagingInfo({
    this.stage,
    this.tCategory,
    this.nCategory,
    this.mCategory,
    this.system,
  });

  final String? stage; // e.g., "Stage IIIA"
  final String? tCategory;
  final String? nCategory;
  final String? mCategory;
  final String? system; // "AJCC" or "clinical" / "pathological"

  @override
  String toString() => stage ?? 'Unknown stage';
}

@immutable
class BiomarkerResult {
  const BiomarkerResult({
    required this.name,
    this.loincCode,
    this.status,
    this.value,
    this.unit,
  });

  final String name;
  final String? loincCode;
  final String? status; // "positive", "negative", etc.
  final double? value;
  final String? unit;

  @override
  String toString() => '$name: ${status ?? value ?? "unknown"}';
}

@immutable
class LabResult {
  const LabResult({
    required this.name,
    required this.loincCode,
    this.value,
    this.unit,
    this.dateTime,
  });

  final String name;
  final String loincCode;
  final double? value;
  final String? unit;
  final DateTime? dateTime;

  @override
  String toString() => '$name: ${value ?? "unknown"} ${unit ?? ""}';
}

@immutable
class PerformanceStatus {
  const PerformanceStatus({
    required this.score,
    this.system = PerformanceStatusSystem.ecog,
  });

  final int score;
  final PerformanceStatusSystem system;

  /// Convert Karnofsky to approximate ECOG.
  int get ecogEquivalent {
    if (system == PerformanceStatusSystem.ecog) return score;
    // Karnofsky to ECOG conversion
    if (score >= 90) return 0;
    if (score >= 70) return 1;
    if (score >= 50) return 2;
    if (score >= 30) return 3;
    return 4;
  }

  @override
  String toString() => '${system.name} $score';
}

enum PerformanceStatusSystem { ecog, karnofsky }

@immutable
class MedicationInfo {
  const MedicationInfo({
    required this.name,
    this.code,
    this.status,
    this.startDate,
    this.endDate,
  });

  final String name;
  final String? code;
  final String? status; // "active", "completed", etc.
  final DateTime? startDate;
  final DateTime? endDate;

  @override
  String toString() => '$name ($status)';
}

@immutable
class ProcedureInfo {
  const ProcedureInfo({
    required this.name,
    this.code,
    this.date,
  });

  final String name;
  final String? code;
  final DateTime? date;

  @override
  String toString() => name;
}

@immutable
class ComorbidityInfo {
  const ComorbidityInfo({
    required this.name,
    this.code,
    this.isActive = true,
  });

  final String name;
  final String? code;
  final bool isActive;

  @override
  String toString() => '$name${isActive ? " (active)" : ""}';
}
