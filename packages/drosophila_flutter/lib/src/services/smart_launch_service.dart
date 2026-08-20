import 'package:drosophila_core/drosophila_core.dart';
import 'package:fhir_r4/fhir_r4.dart';
import 'package:fhir_r4_auth/fhir_r4_auth.dart';

/// Orchestrates SMART on FHIR launch and patient data extraction.
///
/// Handles both EHR launch (from within an EHR with iss/launch params)
/// and standalone launch (user provides FHIR server URL).
class SmartLaunchService {
  SmartLaunchService({required this.config})
      : _client = SmartFhirClient(config: config);

  final SmartConfig config;
  final SmartFhirClient _client;

  /// The authenticated SMART client, available after [login].
  SmartFhirClient get client => _client;

  /// Patient ID from SMART launch context, available after [login].
  String? get patientId => _client.patientContext;

  /// Whether the user is currently authenticated.
  Future<bool> get isAuthenticated => _client.isAuthenticated();

  /// Initiate the OAuth2 authorization flow.
  Future<void> login() async {
    await _client.login();
  }

  /// Build a [PatientProfile] from the FHIR server using launch context.
  ///
  /// Must be called after [login]. Uses the patient ID from the SMART
  /// launch context and the authenticated client's credentials.
  Future<PatientProfile> extractPatientProfile() async {
    final pid = patientId;
    if (pid == null) {
      throw StateError(
        'No patient context available. '
        'Ensure login() completed and the launch provided patient context.',
      );
    }

    final tokens = await _client.getStoredTokens();
    final accessToken = tokens?.accessToken;
    if (accessToken == null) {
      throw StateError('No access token available. Call login() first.');
    }

    final extractService = PatientExtractService(
      fhirBaseUrl: config.fhirBaseUrl.toString(),
      headers: {'Authorization': 'Bearer $accessToken'},
    );

    return extractService.buildProfile(pid);
  }

  /// Extract the patient's display name from the FHIR server.
  Future<String> fetchPatientName() async {
    try {
      final pid = patientId;
      if (pid == null) return 'Patient';

      final response = await _client.get(
        Uri.parse('${config.fhirBaseUrl}/Patient/$pid'),
      );

      if (response.statusCode == 200) {
        final resource = Resource.fromJsonString(response.body);
        if (resource is Patient) {
          final name = resource.name?.firstOrNull;
          if (name != null) {
            final given = name.given?.map((e) => e.toString()).join(' ') ?? '';
            final family = name.family?.toString() ?? '';
            final display = '$given $family'.trim();
            if (display.isNotEmpty) return display;
          }
        }
      }
    } on Exception {
      // Fall through to default
    }
    return 'Patient';
  }

  /// Determine the primary cancer condition for trial search.
  ///
  /// Returns the display name of the patient's primary cancer condition,
  /// or null if none found.
  String? conditionFromProfile(PatientProfile profile) {
    return profile.primaryCancerCondition?.display;
  }

  /// End the session and revoke tokens.
  Future<void> logout() async {
    await _client.logout();
  }

  /// Create a [SmartLaunchService] for an EHR launch.
  ///
  /// Extracts `iss` and `launch` from URL query parameters.
  static SmartLaunchService? fromEhrLaunchParams({
    required String clientId,
    required Uri redirectUri,
    required Map<String, String> queryParameters,
    List<String> scopes = const [
      'launch',
      'patient/Patient.read',
      'patient/Condition.read',
      'patient/Observation.read',
      'patient/MedicationRequest.read',
      'patient/Procedure.read'
    ],
    bool enablePkce = true,
    bool enableOpenId = true,
  }) {
    final iss = queryParameters['iss'];
    final launch = queryParameters['launch'];

    if (iss == null || launch == null) return null;

    return SmartLaunchService(
      config: SmartConfig(
        clientId: clientId,
        fhirBaseUrl: iss.toFhirUri,
        redirectUri: redirectUri,
        launchType: LaunchType.ehr,
        launchToken: launch,
        iss: iss,
        scopes: scopes,
        enablePkce: enablePkce,
        enableOpenId: enableOpenId,
      ),
    );
  }

  /// Create a [SmartLaunchService] for standalone launch.
  static SmartLaunchService forStandalone({
    required String clientId,
    required String fhirBaseUrl,
    required Uri redirectUri,
    List<String> scopes = const [
      'patient/Patient.read',
      'patient/Condition.read',
      'patient/Observation.read',
      'patient/MedicationRequest.read',
      'patient/Procedure.read'
    ],
    bool enablePkce = true,
    bool enableOpenId = true,
  }) {
    return SmartLaunchService(
      config: SmartConfig(
        clientId: clientId,
        fhirBaseUrl: fhirBaseUrl.toFhirUri,
        redirectUri: redirectUri,
        launchType: LaunchType.standalone,
        scopes: scopes,
        enablePkce: enablePkce,
        enableOpenId: enableOpenId,
      ),
    );
  }
}
