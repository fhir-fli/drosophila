/// Flutter UI for Drosophila clinical trial matching.
///
/// Provides a SMART on FHIR app that displays ranked clinical trial
/// matches for cancer patients, plus a CDS Hooks service for EHR
/// integration via patient-view cards.
library drosophila_flutter;

// App
export 'src/app.dart';

// Screens
export 'src/screens/trial_detail_screen.dart';
export 'src/screens/trial_list_screen.dart';

// Widgets
export 'src/widgets/criterion_row.dart';
export 'src/widgets/recruitment_status_badge.dart';
export 'src/widgets/score_ring.dart';
export 'src/widgets/trial_card.dart';
export 'src/widgets/verdict_badge.dart';
export 'src/widgets/verdict_counts.dart';

// Services
export 'src/services/smart_launch_service.dart';
export 'src/services/trial_matching_cds_service.dart';

// Theme
export 'src/theme/drosophila_theme.dart';
