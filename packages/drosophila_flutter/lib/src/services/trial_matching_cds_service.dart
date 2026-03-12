import 'package:drosophila_core/drosophila_core.dart';
import 'package:fhir_r4_cds_hooks/fhir_r4_cds_hooks.dart';

/// CDS Hooks service definition for clinical trial matching.
///
/// Responds to `patient-view` hook with a card summarizing available
/// trial matches and a SMART link to launch the full Drosophila app.
class TrialMatchingCdsService {
  TrialMatchingCdsService({
    required this.smartAppLaunchUrl,
    this.serviceId = 'drosophila-trial-matcher',
  });

  final String smartAppLaunchUrl;
  final String serviceId;

  /// Service definition for CDS Hooks discovery endpoint.
  CdsServiceDefinition get serviceDefinition => CdsServiceDefinition(
        hook: 'patient-view',
        title: 'Clinical Trial Matcher',
        description: 'Matches cancer patients to eligible clinical trials '
            'based on structured FHIR data and parsed eligibility criteria '
            'from ClinicalTrials.gov.',
        id: serviceId,
        prefetch: {
          'patient': 'Patient/{{context.patientId}}',
          'conditions':
              'Condition?patient={{context.patientId}}'
              '&clinical-status=active',
          'observations':
              'Observation?patient={{context.patientId}}'
              '&category=laboratory'
              '&_sort=-date&_count=50',
        },
      );

  /// Build a CDS response from trial match results.
  ///
  /// Returns an info card with match summary and a SMART link to the
  /// full app if there are viable matches.
  CdsResponse buildResponse(List<TrialMatchResult> results) {
    final viable =
        results.where((r) => r.verdict != MatchVerdict.notMet).toList();

    final builder = CdsResponseBuilder();

    if (viable.isEmpty) {
      builder.addInfoCard(
        summary: 'No clinical trial matches found for this patient.',
        sourceLabel: 'Drosophila Trial Matcher',
      );
      return builder.build();
    }

    final eligible =
        viable.where((r) => r.verdict == MatchVerdict.met).length;
    final review =
        viable.where((r) => r.verdict == MatchVerdict.indeterminate).length;

    final summaryParts = <String>[];
    if (eligible > 0) {
      summaryParts.add('$eligible likely eligible');
    }
    if (review > 0) {
      summaryParts.add('$review need review');
    }

    final topTrial = viable.first;
    final detail = StringBuffer()
      ..writeln('**Top match:** ${topTrial.trial.nctId} — '
          '${topTrial.trial.title}')
      ..writeln()
      ..writeln(
          'Score: ${(topTrial.score * 100).round()}% '
          '(${topTrial.metCount} met, '
          '${topTrial.indeterminateCount} indeterminate)');

    builder.addCard(
      summary:
          '${viable.length} clinical trial${viable.length == 1 ? '' : 's'} '
          'may match this patient (${summaryParts.join(', ')})',
      indicator: CdsIndicator.info,
      source: CdsSource(label: 'Drosophila Trial Matcher'),
      detail: detail.toString(),
      links: [
        CdsLink(
          label: 'View trial matches',
          url: smartAppLaunchUrl,
          type: CdsLinkType.smart,
          appContext: 'launch-drosophila',
        ),
      ],
    );

    return builder.build();
  }
}
